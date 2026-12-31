---
name: yeni-parti-almanya-instagram-reels
description: "YENİ Parti Almanya için etkinlik, röportaj veya konuşmadan Instagram Reels, kısa klip veya dikey özet oluştur."
---

# Instagram Reels

Dosya bağlantılarını bu TALIMAT.md dosyasının dizinine göre çöz. Çıktıları proje içindeki ayrı bir iş klasörüne yaz.

Önce [YENİ Parti Almanya kimliğini](../yeni-parti-almanya-kimlik/TALIMAT.md) uygula.

1. Kaydın zaman kodlu dökümünü çıkar. Kullanıcı zaman vermişse o aralığı izle. Yoksa bağlamı tek başına anlaşılır bir bölümü seç. Varsayılan hedef 30–45 saniye. Süre uğruna koşul, özne veya olumsuzluk kesme. Kullanıcıya kaynak zaman aralıklarını bildir.
2. İlk iki saniyede konuyu gerçek bir cümle veya kısa başlıkla kur. Uzun jenerik ekleme. Döküm ve zaman kodlarıyla kesme adaylarını bul, anlamı dinleyerek kontrol et. Dikey kadraj için 1080×1920 kullan. Konuşmacı hareket ediyorsa kadrajı çekim bazında değiştir. Birden çok kişi sığmıyorsa özgün oranı kurumsal zemin üstünde koru.
3. Başlık ve altyazıyı yüzlerden ve sağdaki kontrol alanından uzak tut. Başlangıç payları üstte 250, altta 350, sağda 150, solda 80 piksel. Telefon ölçeğinde doğrula. Altyazıyı son kurguya yeni-parti-almanya-altyazi ile ekle. İkinci dili talep edildiğinde ekle.
4. MP4 ile bir kapak karesi ve kısa paylaşım metni teslim et. İstenmedikçe tarih, slogan veya çağrı üretme.

## Yerel üretim

Önce ffprobe ile görüntü yönü, süre, kare hızı, ses kanalları ve HDR bilgisini oku. Ortamda ffmpeg ve ffprobe kullanılabilir olmalı. Hedef belirtilmediyse MP4, H.264, yuv420p, ses varsa AAC ve +faststart kullan. HDR görüntüyü SDR tesliminde doğru ton eşlemesiyle dönüştür. Baştan, ortadan, sondan ve kesmelerin çevresinden örnek kontrol et. Ses, görüntü, süre ve Türkçe karakterleri doğrula. Yapamadığın kontrolleri bildir.
