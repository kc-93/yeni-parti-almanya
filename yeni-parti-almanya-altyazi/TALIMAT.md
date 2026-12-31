---
name: yeni-parti-almanya-altyazi
description: "YENİ Parti Almanya için TR veya DE döküm, altyazı ve SRT oluştur. Yalnızca istenen dilleri teslim et."
---

# Türkçe ve Almanca altyazı

Dosya bağlantılarını bu TALIMAT.md dosyasının dizinine göre çöz. Çıktıları proje içindeki ayrı bir iş klasörüne yaz.

Önce [YENİ Parti Almanya kimliğini](../yeni-parti-almanya-kimlik/TALIMAT.md) uygula.

1. Son kurgu üzerinden çalış. Mevcut güvenilir SRT varsa önce zamanlarını doğrula. Yoksa boş bir iş dizininde şu örneği gerçek yollarla uygula. Almanca kaynakta tr yerine de kullan. WHISPER_MODEL değişkenine mevcut çok dilli modelin dosya yolunu, video değişkenine girdi yolunu ata.

    ffmpeg -n -i "$video" -vn -ac 1 -ar 16000 -c:a pcm_s16le ses.wav
    whisper-cli -ng -m "$WHISPER_MODEL" -l tr -f ses.wav -osrt -of kaynak

2. Sesle karşılaştır. Ad, unvan, rakam ve olumsuzluklara dikkat et. Sessizlikte uydurulan satırları çıkar. Anlaşılmayan bölümleri zaman koduyla bildir. Whisper çeviri modunu Almanca için kullanma. Cümleyi bağlamıyla kendin çevir, konuşmacının üslubunu ve anlamını koru. Kurumun özgün adını ve adresi değiştirme.
3. İki dilde eşleşen zaman aralıkları oluştur. UTF-8 SRT, artan numara, HH:MM:SS,mmm biçimi, çakışmasız ve video sınırları içinde pozitif süreler kullan. Dil başına en fazla iki satır, yatayda yaklaşık 42, dikeyde 30 karakter ve saniyede yaklaşık 17 karakter hedefle. Anlam gruplarından böl.
4. İki dil istendiğinde ayrı tr.srt ve de.srt ver. Videoya iki dili birlikte basmak istenirse Türkçe üstte Almanca altta olacak şekilde kısa satırlar kur. Aptos ile ASS ve FFmpeg subtitles filtresini kullan. Seçilebilir MP4 altyazısında mov_text ile tur ve deu dil etiketleri kullan. Başta, ortada ve sonda eşleşmeyi doğrula.

## Yerel üretim

Önce ffprobe ile görüntü yönü, süre, kare hızı, ses kanalları ve HDR bilgisini oku. Ortamda ffmpeg ve ffprobe kullanılabilir olmalı. Hedef belirtilmediyse MP4, H.264, yuv420p, ses varsa AAC ve +faststart kullan. HDR görüntüyü SDR tesliminde doğru ton eşlemesiyle dönüştür. Baştan, ortadan, sondan ve kesmelerin çevresinden örnek kontrol et. Ses, görüntü, süre ve Türkçe karakterleri doğrula. Yapamadığın kontrolleri bildir.
