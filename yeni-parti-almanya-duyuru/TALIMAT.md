---
name: yeni-parti-almanya-duyuru
description: "YENİ Parti Almanya için etkinlik afişi, duyuru, kutlama veya anma görsellerini üret. Birden çok boyut, tasarım karşılaştırması ve PNG çıktısı için kullan."
---

# Duyuru Fabrikası

Dosya bağlantılarını bu TALIMAT.md dosyasının dizinine göre çöz. Çıktıları proje içindeki ayrı bir iş klasörüne yaz.

Önce [YENİ Parti Almanya kimliğini](../yeni-parti-almanya-kimlik/TALIMAT.md) uygula.

1. [Üretim ve şema](uretim/AKIS.md) ile [örnek girdi](references/tasarim.json) dosyalarını kullan. Konu, başlık, ton, dil ve ölçüyü kullanıcının anlatımından çıkar. Yön seçilmediyse bilgi sırası ve yerleşimi farklı üç yön geliştir. Onaylanmış bir tasarımı uyarlarken yönünü koru.
2. Yayın dili için @yenipartiyiz, @yeniiletisiim, @eczozgurozel ve @nurhayataltaca hesapları önceki görsel referanslardır. Kişisel görüşleri kuruma atfetme. Anma ve bayramlarda ilgili güne ait doğrulanabilir özgün kaynakları incele, erişim sınırını bildir, yeni tasarım planını kullanıcıya göster. Onaylı yönü tekrar sorma.
3. Yeni çalışma dizininde tasarim.json oluştur. Her yön için her boyutu bir kez çiz. Seride her kare ayrı girdi alır. `proje` bu TALIMAT.md dosyasını içeren klasördür. Çalışma dizininden `python3 "$proje/uretim/derle.py" tasarim.json --output kontrol` çalıştır. Her denemede yeni çıktı klasörü kullan.
4. PNG ve kontrol.json dosyalarını incele. Her tuvalde bir kare logo için yer ayır. Fotoğraf gerektiğinde izinli görseli ve kimlik dosyasını kullanarak uygun araçla ayrıca düzenle. Ana teslim PNG, gerekirse karşılaştırma için onizleme.html ve gorseller.zip. Kullanıcıya doğrulanmamış bilgileri belirt.

Paketin PNG motoru macOS, Swift, Python 3 ve Aptos gerektirir. Diğer ortamlarda mevcut bir SVG veya HTML çizim aracıyla aynı ölçülerde tasarım oluştur. Yazı tipi, yerleşim ve dışa aktarımı doğrulayamıyorsan sonucu taslak olarak belirt.
