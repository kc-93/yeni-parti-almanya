# Almanya için üretim

## Kullanıcıyla çalışma

1. Talebi kısa brief'e çevir: içerik türü, amaç, kesin metin/bilgiler, dil, boyut, varsa görsel ve üslup tercihi. Kullanıcıdan teknik komut isteme. Eksik tarih, adres, unvan veya doğrulanacak anma bilgisi varsa bir arada sor. Bilgiler verilmişse yeniden sorma.
2. İş klasörü aç: `isler/YYYY-AA-GG-konu/`. Talebi ve teyit durumunu `brief.md` içine kısa yaz. Yeni sohbet tüm geçmişi değil bu brief'i okur.
3. Varsayılan olarak üç tasarım yönü düşün. Her yönü bir cümleyle tanımla. Bilgi hiyerarşisi, tipografi ve kompozisyon farklı olsun. Sadece bir renk varyasyonu üretme. Yönler kullanıcının işi için o anda tasarlanır; deneme işini her defasında doldurulacak şablona dönüştürme.
4. `tasarim.json` içinde her yönün istenen boyutlarını ayrı tasarla. Mevcut motor fotoğrafsız kompozisyonları destekler. Yeni görsel öğe gerekiyorsa uygun kaynak/araç ve kullanıcı talebi kapsamında ekle; bu sınırı saklama.
5. Aşağıdaki komutla çiz. Metin ölçümü, kurulu font, logo oranı, güvenli alan ve çakışma kontrolleri geçmedikçe üretim tamamlanmaz. Başlık küçültme yalnızca `shrink: true` verilmiş metinde ve en fazla yüzde 15 uygulanır.
6. Oluşan PNG'leri doğrudan görsel olarak incele. Otomatik kutu kontrolleri estetik kaliteyi veya tüm okunurluk sorunlarını kanıtlamaz. Telefon boyutunda başlık/tarih/yer ayrımına bak. İstenen metnin aynen kaldığını kontrol et.
7. PNG'leri veya karşılaştırma görselini kullanıcıya göster. Gerekirse HTML inceleme sayfasını ve bütün PNG'leri içeren ZIP'i ver. Seçtiği yönün adını söylemesi yeterlidir; yeni teknik prompt gerekmez.
8. Seçilen yönü düzelt, kaynağını sakla ve çıktıyı kontrol et. Yayın yapma.

## Başlık ve temadan tasarım fikrine

Kullanıcının doğal anlatımından `brief.headline` (afişte kullanılacak başlık), `brief.theme` (konu/tema), `brief.tone` (istenen hava) çıkar. Tema başlıktan açıkça anlaşılıyorsa bunu yorumlayabilirsin; tarih, kişi veya yer gibi olguları aynı şekilde türetme. Kullanıcının üslup tercihi yoksa içeriğe uygun bir yön öner; önemsiz ayrıntılar için işi durdurma.

Tasarımda önce bir görsel fikir seç, sonra tipografi, boşluk, şekiller ve bilgi sırasını buna göre kur. Örnek düşünce yönleri:

| İçerik | Araştırılabilecek görsel fikir |
| --- | --- |
| Dayanışma ve buluşma | Birleşen parçalar, ortak merkez veya konuşma ritmi. |
| Kültür ve sanat | Afiş ritmi, katmanlar, sahne/çerçeve ilişkisi. |
| Anma | Sakin boşluk, ölçülü hiyerarşi, hatırayı öne çıkaran sade bir kompozisyon. |
| Eğitim | Sayfa düzeni, öğrenme süreci veya çizgi ritmi. |

Bunlar hazır tema eşleştirmeleri veya zorunlu semboller değildir. Her işte başlığın anlamına uygun fikir geliştir; üç mevcut denemeyi doldurup yeniden sunma. Gerekli özel çizim/illüstrasyon bu motorun kapsamını aşarsa uygun görsel üretim aracını ve kullanıcı talebini değerlendir. Fotoğraf ve özgün logo kuralları geçerlidir.

Her yönün `reason` alanında temayla ilişkisini bir cümleyle kaydet. İnceleme sayfasında başlık, tema, hava ve açılabilir “Temayla bağlantısı” açıklaması gösterilir. Kod bu alanların varlığını ve başlığın görselde korunmasını kontrol eder; açıklamanın tasarımla gerçekten örtüştüğünü Claude Code görsel olarak değerlendirmelidir. HTML'nin içinde otomatik bir dil modeli yoktur.

## Üretim

Yeni iş klasöründen, proje değişkenini yeni-parti-almanya-duyuru klasörüne ayarlayarak çalıştır.

```sh
python3 "$proje/uretim/derle.py" tasarim.json --output kontrol
```

Çıktılar işin `ciktilar/` klasörüne yazılır: her yön/boyut için PNG, `tasarim-onizleme.png`, `onizleme.html`, `gorseller.zip`, `aciklama.txt` ve `kontrol.json`.

Üretici bu sürümde macOS, Swift ve kurulu Aptos kullanır. Font dosyalarını kopyalamaz veya gömmez. Üretilen PNG'ler ve HTML başka cihazlarda da açılır; bunları görüntülemek için Aptos kurulumu gerekmez. Python ve Swift standart kütüphaneleri dışında bağımlılık yoktur.

## Kaynak biçimi

En üstte `version: 1`, güvenli `id`, `title`, `status`, `pending`, `caption`, `concepts` bulunur. Durum `ornek`, `taslak` veya `hazir` olabilir. Örnek ve taslak durumları her PNG'nin altına işlenir. Teyit bekleyen iş hazır olarak işaretlenemez.

Yeni işlerde ayrıca `brief: {"headline": "...", "theme": "...", "tone": "..."}` bulunur. Bu alan varsa her yönün dolu bir `reason` açıklaması olması ve her tuvalin başlığı içermesi zorunludur. Satır sonu değişikliği kabul edilir. Bir tuval farklı dildeyse doğrulanmış çevirisini `board.headline` ile belirt. Eski, brief alanı olmayan kaynaklar geriye uyumlu olarak açılır.

Her tasarım yönü `id`, `name`, `description`, `boards` içerir. Her tuvalin `format`, `background`, `elements` alanları vardır. Boyutlar: `gonderi` 1080×1350, `hikaye` 1080×1920, `kare` 1080×1080, `yatay` 1200×675. Ek çıktı boyutları aynı kaynak biçimi genişletilerek eklenebilir; basılabilir PDF bu sürümde yoktur.

Öğelerin konumu üst-sol köşeden piksel cinsindendir. Her öğede benzersiz `id`, `type`, `x`, `y`, `w`, `h` bulunur:

| Tür | Ek alanlar |
| --- | --- |
| `text` | `text`, `size`, `weight` (300/400/600/700/800), `color`; isteğe bağlı `leading`, `tracking`, `align` ve `shrink`. Sert satır sonu için `\n`. |
| `logo` | `surface`: logonun yerleştirildiği gerçek zemin. Her zeminde beyaz kare içinde özgün `ALMANYA.png` kullanılır. Her tuvalde tek logo ve w=h gerekir. |
| `rect`, `ellipse` | `fill` ve/veya `stroke`; isteğe bağlı `strokeWidth`. |
| `polygon` | `points`: kendi kutusu içinde 0–1 aralığında köşe çiftleri; `fill` ve/veya `stroke`. |

Renkler derle.py içindeki PALETTE listesindeki birebir HEX paletidir. Açık tonları metin rengi yapma. Ana tuval zemini beyaz, kırmızı veya koyu gridir. Alt bölümün zemini ana zeminden farklıysa `footerSurface` belirt; taslak/örnek işaretinin doğru kontrastla basılmasını sağlar.

Yazı ve logolar tuvalin yanlarından 64 px, yatayda 48 px içeride kalır; hikâyede üst-alt boşluk 250 px'dir. Geometrik dekorlar kenardan taşabilir. Yazı/logo çakışması hata verir. Çıktı adı iş kimliği, yön ve boyuttan oluşur. `kontrol.json` gerçek metinleri, satır sayısını, kullanılan boyutları ve sınırları kaydeder.

`references/tasarim.json` kaynak biçiminin somut örneğidir. Yalnızca ilgili düzeni veya alanı oku; büyük önizleme HTML'inin base64 verisini bağlama taşıma.
