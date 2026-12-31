---
name: yeni-parti-almanya-jenerik
description: "YENİ Parti Almanya için video açılışı, kapanışı veya logo animasyonu hazırla. Mevcut videoya sadece istenirse ekle."
---

# Video jeneriği

Dosya bağlantılarını bu TALIMAT.md dosyasının dizinine göre çöz. Çıktıları proje içindeki ayrı bir iş klasörüne yaz.

Önce [YENİ Parti Almanya kimliğini](../yeni-parti-almanya-kimlik/TALIMAT.md) uygula.

1. Ana videonun oranını, kare hızını ve ses yapısını koru. Bağımsız üretimde aksi belirtilmedikçe 1920×1080 ve 30 fps, Reels için 1080×1920 seç. Özgün Almanya logosunu doğrula.
2. Açılışa 1,5 saniye, kapanışa 2,5 saniye ayır. Kısa Reels için açılışı yarım saniyelik işarete indir veya görüntü üstüne yerleştir. Remotion kuruluysa Remotion ile kare bazlı hareket kullan. Aksi halde FFmpeg ile ölçek, overlay ve fade uygula.
3. Örnek hareket 30 fps’de ilk 8 karede ince bir kırmızı çizgi belirir, sonraki 10 karede logo opaklığı artar, kalan sürede sabit kalır. Logo oranını koru. Kapanışta yalnızca doğrulanmış iletişim bilgisi veya kullanıcı metnini göster. Kullanıcı ses vermediyse müzik ekleme. Konuşmanın başını ve sonunu kesme.
4. Ayrı açılış ve kapanış klipleriyle tekrar üretim için kaynak veya komutları ver. Birleştirirken çözünürlük, zaman tabanı ve ses formatını eşleştir, gerekiyorsa sessiz ses kanalı ekle. Altyazı zamanlarını eklenen açılış kadar kaydır. İlk, orta ve son karelerde logo ve geçişleri kontrol et.

## Yerel üretim

Önce ffprobe ile görüntü yönü, süre, kare hızı, ses kanalları ve HDR bilgisini oku. Ortamda ffmpeg ve ffprobe kullanılabilir olmalı. Hedef belirtilmediyse MP4, H.264, yuv420p, ses varsa AAC ve +faststart kullan. HDR görüntüyü SDR tesliminde doğru ton eşlemesiyle dönüştür. Baştan, ortadan, sondan ve kesmelerin çevresinden örnek kontrol et. Ses, görüntü, süre ve Türkçe karakterleri doğrula. Yapamadığın kontrolleri bildir.
