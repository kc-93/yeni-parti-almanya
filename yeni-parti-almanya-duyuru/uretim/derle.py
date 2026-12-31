#!/usr/bin/env python3
"""İşe özel çizimlerden doğrulanmış PNG'ler ve çevrimdışı bir inceleme sayfası üretir."""
import argparse
import base64
import html
import json
import math
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import zipfile

ROOT = Path(__file__).resolve().parents[1]
SIZES = {"gonderi": (1080, 1350), "hikaye": (1080, 1920),
         "kare": (1080, 1080), "yatay": (1200, 675)}
PALETTE = {"#EC1E27", "#393536", "#FFFFFF", "#EE353D", "#F04B52", "#F26268",
           "#F4787D", "#F58E93", "#F7A5A9", "#F9BBBE", "#FBD2D4", "#FDE8E9",
           "#4D4A4A", "#615D5E", "#757273", "#888686", "#9C9A9A", "#B0AEAF",
           "#C3C2C2", "#D7D7D7", "#EBEAEB"}
SLUG = re.compile(r"[a-z0-9]+(?:-[a-z0-9]+)*\Z")


def require(condition, message):
    if not condition:
        raise ValueError(message)


def number(value):
    return isinstance(value, (int, float)) and not isinstance(value, bool) and math.isfinite(value)


def normalize_copy(text):
    return re.sub(r"\s+", " ", text).strip().casefold()


def validate(job):
    require(isinstance(job, dict) and job.get("version") == 1, "Çizim dosyasının sürümü 1 olmalı.")
    require(bool(SLUG.fullmatch(job.get("id", ""))), "İş kimliği güvenli bir dosya adı olmalı.")
    require(isinstance(job.get("title"), str) and job["title"].strip(), "İşin adı eksik.")
    require(job.get("status") in ("ornek", "taslak", "hazir"), "İşin durumu belirtilmeli.")
    require(isinstance(job.get("caption", ""), str), "Açıklama bir metin olmalı.")
    require(isinstance(job.get("pending", []), list) and
            all(isinstance(s, str) for s in job.get("pending", [])), "Eksik bilgiler metin listesi olmalı.")
    require(not (job["status"] == "hazir" and job.get("pending")), "Teyit bekleyen iş hazır işaretlenemez.")
    brief = job.get("brief")
    if brief is not None:
        require(isinstance(brief, dict), "Tasarım bilgileri bir nesne olmalı.")
        for key, label in (("headline", "Başlık"), ("theme", "Tema"), ("tone", "İstenen hava")):
            require(isinstance(brief.get(key), str) and brief[key].strip(), f"Tasarım bilgisi eksik: {label}.")
    concepts = job.get("concepts")
    require(isinstance(concepts, list) and 1 <= len(concepts) <= 6, "Bir işte 1–6 tasarım yönü bulunmalı.")
    seen = set()
    for concept in concepts:
        cid = concept.get("id", "")
        require(bool(SLUG.fullmatch(cid)) and cid not in seen, "Tasarım kimlikleri benzersiz olmalı.")
        seen.add(cid)
        require(isinstance(concept.get("name"), str) and concept["name"].strip(), "Tasarım adı eksik.")
        require(isinstance(concept.get("description", ""), str), "Tasarım açıklaması metin olmalı.")
        if brief is not None:
            require(isinstance(concept.get("reason"), str) and concept["reason"].strip(),
                    "Her tasarım yönünün temayla bağlantısı açıklanmalı.")
        boards = concept.get("boards")
        require(isinstance(boards, list) and 1 <= len(boards) <= 4, "Her tasarımda 1–4 boyut bulunmalı.")
        formats = set()
        for board in boards:
            fmt = board.get("format")
            require(fmt in SIZES and fmt not in formats, "Boyut desteklenmeli ve aynı tasarımda tekrarlanmamalı.")
            formats.add(fmt)
            require(board.get("background") in ("#FFFFFF", "#393536", "#EC1E27"), "Ana zemin kurumsal renk olmalı.")
            require(board.get("footerSurface", board["background"]) in ("#FFFFFF", "#393536", "#EC1E27"), "Alt bölüm zemini kurumsal renk olmalı.")
            elements = board.get("elements")
            require(isinstance(elements, list) and 1 <= len(elements) <= 100, "Çizim öğeleri eksik veya fazla.")
            require(sum(el.get("type") == "logo" for el in elements) == 1, "Her tuvalde bir Almanya logosu olmalı.")
            ids = set()
            for el in elements:
                label = f"{cid}/{fmt}/{el.get('id', '?')}"
                require(bool(SLUG.fullmatch(el.get("id", ""))) and el["id"] not in ids, f"{label}: öğe kimliği hatalı.")
                require(not el["id"].startswith("system-"), f"{label}: bu kimlik sistem işaretleri için ayrıldı.")
                ids.add(el["id"])
                kind = el.get("type")
                require(kind in ("text", "logo", "rect", "ellipse", "polygon"), f"{label}: öğe türü desteklenmiyor.")
                require(all(number(el.get(k)) for k in ("x", "y", "w", "h")), f"{label}: konum/boyut sayı olmalı.")
                require(el["w"] > 0 and el["h"] > 0, f"{label}: boyutlar pozitif olmalı.")
                for key in ("color", "fill", "stroke"):
                    if key in el:
                        require(el[key] in PALETTE, f"{label}: kurumsal palet dışı renk.")
                if kind == "text":
                    require(isinstance(el.get("text"), str) and el["text"].strip(), f"{label}: metin eksik.")
                    require(number(el.get("size")) and 12 <= el["size"] <= 500, f"{label}: yazı boyutu hatalı.")
                    require(el.get("weight", 400) in (300, 400, 600, 700, 800), f"{label}: Aptos ağırlığı desteklenmiyor.")
                    require(el.get("color") in ("#FFFFFF", "#393536", "#EC1E27"), f"{label}: metin ana kurumsal renklerden biri olmalı.")
                    require(number(el.get("leading", 1.12)) and .8 <= el.get("leading", 1.12) <= 2, f"{label}: satır aralığı hatalı.")
                    require(number(el.get("tracking", 0)), f"{label}: harf aralığı sayı olmalı.")
                    require(el.get("align", "left") in ("left", "center", "right"), f"{label}: hizalama hatalı.")
                    require(isinstance(el.get("shrink", False), bool), f"{label}: küçültme seçimi doğru/yanlış olmalı.")
                    require(not el.get("allowOverlap", False), f"{label}: metin çakışma kontrolü kapatılamaz.")
                elif kind == "logo":
                    require(el["w"] == el["h"], f"{label}: Almanya logosu kare olmalı.")
                    require(el.get("surface") in ("#FFFFFF", "#393536", "#EC1E27"), f"{label}: logo zemini belirtilmeli.")
                    require(not el.get("allowOverlap", False), f"{label}: logo çakışma kontrolü kapatılamaz.")
                elif kind == "polygon":
                    points = el.get("points", [])
                    require(isinstance(points, list) and len(points) >= 3 and
                            all(isinstance(p, list) and len(p) == 2 and
                                all(number(n) and 0 <= n <= 1 for n in p) for p in points), f"{label}: çokgen noktaları 0–1 aralığında olmalı.")
                if kind in ("rect", "ellipse", "polygon"):
                    require("fill" in el or "stroke" in el, f"{label}: dolgu veya çizgi gerekli.")
                    require(number(el.get("strokeWidth", 2)) and 0 < el.get("strokeWidth", 2) <= 200, f"{label}: çizgi kalınlığı hatalı.")
            if brief is not None:
                headline = board.get("headline", brief["headline"])
                require(isinstance(headline, str) and headline.strip(), "Tuval başlığı metin olmalı.")
                actual_copy = " ".join(el["text"] for el in elements if el["type"] == "text")
                require(normalize_copy(headline) in normalize_copy(actual_copy),
                        f"{cid}/{fmt}: verilen başlık tasarımda bulunmuyor.")
    return job


def data_url(path, mime="image/png"):
    return f"data:{mime};base64," + base64.b64encode(path.read_bytes()).decode("ascii")


def compile_job(source, output=None):
    source = Path(source).resolve()
    job = validate(json.loads(source.read_text(encoding="utf-8")))
    out = Path(output).resolve() if output else source.parent / "ciktilar"
    out.parent.mkdir(parents=True, exist_ok=True)
    swift = shutil.which("swift")
    require(swift is not None and sys.platform == "darwin", "PNG üretimi için bu sürümde macOS ve Swift gerekli.")
    cache = Path(tempfile.gettempdir()) / "yeni-parti-almanya-swift-cache"
    cache.mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="tasarim-", dir=str(out.parent)) as tmp:
        stage = Path(tmp)
        env = dict(os.environ, CLANG_MODULE_CACHE_PATH=str(cache))
        command = [swift, "-module-cache-path", str(cache), str(ROOT / "uretim/ciz.swift"),
                   str(source), str(stage), str(ROOT.parent / "yeni-parti-almanya-kimlik")]
        run = subprocess.run(command, capture_output=True, text=True, env=env)
        if run.returncode:
            raise ValueError((run.stderr or run.stdout).strip())
        report = json.loads((stage / "kontrol.json").read_text())
        preview_data = {"title": job["title"], "status": job["status"], "caption": job.get("caption", ""),
                        "pending": job.get("pending", []), "brief": job.get("brief"), "concepts": []}
        png_files = []
        for concept in job["concepts"]:
            item = {k: concept.get(k, "") for k in ("id", "name", "description", "reason")}
            item["boards"] = []
            for board in concept["boards"]:
                name = f"{job['id']}_{concept['id']}_{board['format']}.png"
                png_files.append(stage / name)
                w, h = SIZES[board["format"]]
                item["boards"].append({"format": board["format"], "width": w, "height": h,
                                       "filename": name, "src": data_url(stage / name),
                                       "alt": concept["name"] + ". " + " · ".join(
                                           e["text"].replace("\n", " ") for e in board["elements"] if e["type"] == "text")})
            preview_data["concepts"].append(item)
        with zipfile.ZipFile(stage / "gorseller.zip", "w", compression=zipfile.ZIP_DEFLATED) as z:
            for path in png_files:
                z.write(path, path.name)
            z.writestr("aciklama.txt", job.get("caption", ""))
        template = (ROOT / "uretim/inceleme.html").read_text()
        payload = json.dumps(preview_data, ensure_ascii=False).replace("<", "\\u003c").replace("&", "\\u0026")
        page = template.replace("__JOB_JSON__", payload).replace("__ZIP_DATA__", data_url(stage / "gorseller.zip", "application/zip"))
        page = page.replace("__PAGE_TITLE__", html.escape(job["title"]))
        (stage / "onizleme.html").write_text(page, encoding="utf-8")
        (stage / "aciklama.txt").write_text(job.get("caption", ""), encoding="utf-8")
        out.mkdir(parents=True, exist_ok=True)
        for path in stage.iterdir():
            shutil.copy2(path, out / path.name)
    return {"output": str(out), "png_count": len(png_files), "checks": report["summary"]}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", help="İşe özel tasarim.json dosyası")
    parser.add_argument("--output", help="Çıktı klasörü; varsayılan: işin ciktilar klasörü")
    args = parser.parse_args()
    try:
        print(json.dumps(compile_job(args.source, args.output), ensure_ascii=False))
    except (ValueError, OSError, KeyError, TypeError) as error:
        print(f"Üretim tamamlanamadı: {error}", file=sys.stderr)
        sys.exit(1)
