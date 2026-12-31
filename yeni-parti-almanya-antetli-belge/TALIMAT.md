---
name: yeni-parti-almanya-antetli-belge
description: "YENİ Parti Almanya için A4 antetli yazı, bildirim, davet, resmî yazışma veya tamamlanmış tutanak gövdesinden PDF oluştur."
---

# Antetli belge

Dosya bağlantılarını bu TALIMAT.md dosyasının dizinine göre çöz. Çıktıları proje içindeki ayrı bir iş klasörüne yaz.

Önce [YENİ Parti Almanya kimliğini](../yeni-parti-almanya-kimlik/TALIMAT.md) uygula.

1. Metni kaynak dilinde düzenle. Onaylı metni ve tutanak gövdesini değiştirme. Konu, muhatap, karar numarası, tarih, unvan, yetki beyanı ve imzayı sadece kaynaktan al.
2. [Boş A4 Almanya antetini](assets/antet.pdf) ve [LaTeX şablonunu](references/antetli-belge.tex) yeni iş klasörüne aynı adlarla kopyala. Üstte 53, altta 44, sağ ve solda 25 mm pay var. Orijinal PDF her sayfada kendi boyunda ortalanır. Sol üstte özgün Almanya logosu, sağ üstte kırmızı Aptos ile yalnızca “Almanya” ve sayfa altında kırmızı yay bulunur. Antet zaten tek logo içerir. Üzerine ikinci bir logo veya tam sayfa süs katmanı ekleme. Sol üst köşeyi büyüterek çift kontur olmadığını doğrula. Logoyu ortalama, bölge adına “Birliği” ekleme. İletişim alanını boş bırak. A4 üzerinde görünür logo soldan 16,9 mm ve üstten 19,3 mm, bölge yazısı soldan 153,5 mm ve üstten yaklaşık 19,2 mm başlar.
3. Aynı klasörde UTF-8 `icerik.tex` oluştur. Düz metinde LaTeX özel karakterlerini kaçır. Kullanıcı girdisini komut olarak çalıştırma. Başlık için `\belgebasligi{...}` kullan. Sayfa numarası istendiğinde çalışma kopyasında `\sayfanumarasifalse` yerine `\sayfanumarasitrue` yaz.
4. Yerel Aptos ailesini kullan. Gerekirse Aptos.ttf, Aptos-Bold.ttf, Aptos-Italic.ttf ve Aptos-Bold-Italic.ttf dosyalarını geçici derleme klasörüne al. Fontları teslim paketine koyma. Tectonic için `tectonic --keep-logs antetli-belge.tex` veya XeLaTeX için `xelatex -no-shell-escape -halt-on-error antetli-belge.tex` kullan.
5. Logda eksik karakter ve taşma ara. A4 sayfalarını görüntüle, PDF metnini ve imza bloklarını kaynakla karşılaştır. Son PDF'yi teslim et. Eksik bileşen varsa metni taslak olarak sun.
