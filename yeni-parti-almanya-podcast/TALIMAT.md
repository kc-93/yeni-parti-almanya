---
name: yeni-parti-almanya-podcast
description: "YENİ Parti Almanya için sesli ya da görüntülü podcast, panel ve röportajı düzenle, mikrofonları eşleştir ve sesi dengele."
---

# Podcast kurgusu

Dosya bağlantılarını bu TALIMAT.md dosyasının dizinine göre çöz. Çıktıları proje içindeki ayrı bir iş klasörüne yaz.

Önce [YENİ Parti Almanya kimliğini](../yeni-parti-almanya-kimlik/TALIMAT.md) uygula.

1. FFmpeg ve ffprobe ile kanalları ölç. Ayrı mikrofonlarda aynı konuşma anını başta ve sonda eşleştir. Kaymayı düzeltip fazı kontrol et. Doğal duraklamaları koru.
2. Önce gürültü tabanını örnekle. Başlangıç taraması için silencedetect=noise=-35dB:d=0.8 kullan. Tüm ilgili kanallarda sessiz olan bölümleri aday say. Sözcük çevresinde yaklaşık 0,15–0,25 sn bırak. Soru, kahkaha, vurgu ve itirazları koru. Tam bölümde toplam süre sınırı koyma.
3. Görüntü ve sesi aynı kesme listesiyle düzenle. Ani ses kesimlerine kısa geçiş ekle. Gerektiğinde hafif gürültü azalt, konuşma bozulursa geri al. Son karışımı loudnorm ile iki geçişte ölç ve düzenle. Kullanıcı başka hedef vermediyse stereo için −16 LUFS, mono için −19 LUFS ve en fazla −1,5 dBTP hedefle. Kodlama sonrasında tekrar ölç.
4. Kaynak biçimine uygun bitmiş bölüm, başlangıç ve bitiş süreleri, kesme listesi ve ölçülen ses değerlerini ver. Bölüm başlıklarını son zaman çizelgesine göre oluştur. İstenen altyazıyı son kurgudan çıkar.

## Yerel üretim

Önce ffprobe ile görüntü yönü, süre, kare hızı, ses kanalları ve HDR bilgisini oku. Ortamda ffmpeg ve ffprobe kullanılabilir olmalı. Hedef belirtilmediyse MP4, H.264, yuv420p, ses varsa AAC ve +faststart kullan. HDR görüntüyü SDR tesliminde doğru ton eşlemesiyle dönüştür. Baştan, ortadan, sondan ve kesmelerin çevresinden örnek kontrol et. Ses, görüntü, süre ve Türkçe karakterleri doğrula. Yapamadığın kontrolleri bildir.
