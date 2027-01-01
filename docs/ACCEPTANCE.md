# Kabul testleri raporu (K01–K39)

Tarih: 2026-12-30 (ilk rapor 2026-12-20) · Flutter 3.50.1 · Windows 11 geliştirme makinesi; Android öykünücüsü (Pixel 7 profili, API 35) ve başsız Chrome.
Komut: `flutter test` (otomatik testler `test/` klasöründe). Durumlar: **Geçti**, **Kısmen** (otomatik kısım geçti, bir bölümü elle/cihazda doğrulanmadı), **Çalıştırılamadı**.

| No | Kriter (özet) | Durum | Kanıt | Not |
| --- | --- | --- | --- | --- |
| K01 | 84 × 56, 14 ct, 5 cm pay → 15,24 × 10,16 cm desen, 25,24 × 20,16 cm kumaş | Geçti | `engine_test.dart` K01 | Satın alma önerisi yukarı yuvarlanır (26 × 21 cm). |
| K02 | 60 × 60/15 renk ücretsiz; 61 × 60 veya 16 renk Pro | Geçti | `storage_app_test.dart` K02, `k02_flow_test.dart` | Sınır mantığı ve `fitSettingsToLimits` (yatay/dikey oranlar) test edildi. Arayüz akışı: Kurulum ekranında 84 × 56/16 renk → "Pro önizleme" → ödeme sayfasında "Ücretsiz sınırlara indir" → 60 × 40/15 renk proje oluşur, fotoğraf korunur, Pro açılmaz. |
| K03 | Sabit görsel + tohum, üç çalıştırma aynı | Geçti | `engine_test.dart` K03 | Grid, kodlar ve semboller birebir aynı. |
| K04 | ΔE00 (Sharma çiftleri) ≈ 2,0425 ± 0,0001, sıfır ve simetri | Geçti | `engine_test.dart` K04 | Sharma tablosundan ek çiftler de doğrulandı. |
| K05 | Saydam alan, tek renk, döndürülmüş JPEG | Geçti | `engine_test.dart` K05 | Siyah hale yok; EXIF yönü 6 doğru; tek renk → tek kod. |
| K06 | Yalnız K001/K003 envanteri, K003 miktarı belirsiz | Geçti | `acceptance_extra_test.dart` K06 | Başka kod yok; belirsiz stok "Miktar bilinmiyor" olarak ayrılır; boş envanterde hata, sessiz geri dönüş yok. |
| K07 | İzole nokta, korumalı göz, çapraz çizgi, boş alan | Geçti | `engine_test.dart` K07 | Korunan ve elle düzenlenen hücreler değişmez; geri alma tam eşleşir (`storage_app_test.dart` birleştirme/geri alma). |
| K08 | 4 704 kare, 504 boş, 1 050 tamam → %25 | Geçti | `engine_test.dart` K08 | Sürüklemede aynı kare iki kez geçilince sayım bozulmaz. |
| K09 | Zorla kapatma sonrası ilerleme korunur | Geçti | `storage_app_test.dart` K09 | Her işaretleme hareketi atomik olay olarak hemen yazılır; kapatmadan sonra yeni depo örneği olayları yeniden oynatır, tekrar eden olay tek uygulanır. Günlük anahtarları yeniden 1'den başlasa da kalan her kayıt oynatılır (D59, `audit3_regression_test.dart`). Konum/odak rengi 0,6 sn gecikmeli ve uygulama arka plana geçerken kaydedilir; Android öykünücüsünde 54 kare işaretlendi, `am force-stop` ile süreç öldürüldü; yeniden açılışta "%2,3 tamam" geri geldi. |
| K10 | Boyut değiştir ve önceki revizyona dön | Geçti | `storage_app_test.dart` K10 | Düzenleme → yeni revizyon, eski revizyona kayıpsız dönüş. Boyut değiştirme (10 × 8 → 12 × 9) yeni revizyonda işaret taşımaz, eski revizyona dönünce 20 işaret geri gelir; aynı boyutta yeniden üretimde yalnız rengi değişmeyen hücrelerin işareti taşınır (D18). |
| K11 | 84 × 56, 40 × 40 sayfa → 6 şema sayfası, 4 704 koordinat | Geçti | `pdf_backup_test.dart` K11 | Letter, vurgu ve 25 hücre/sayfa ile 12 sayfa da üretildi. |
| K12 | Kalibre edilmiş iplik → 9,9 m ihtiyaç, 5,9 m açık, 1 çile | Geçti | `engine_test.dart` K12 | |
| K13 | Bozuk yedek, geçersiz grid, yeni şema sürümü | Geçti | `pdf_backup_test.dart` K13 | Açıklamalı hata; mevcut veri değişmez. İçe aktarma yeni kimlikle kopya oluşturur. |
| K14 | Ağ kapalıyken çalışma | Geçti | `acceptance_extra_test.dart` K14 | Uygulama kodunda ağ isteği yok, yazı tipleri ve katalog pakette; tüm testler ağsız çalışır. Android öykünücüsünde uçak modunda uygulama açıldı, proje açıldı ve PDF üretilip önizlendi. Web: `tool/web_offline_check.dart` sunucuyu kapatıp yeniden yükledi; uygulama service worker önbelleğinden açıldı, üçüncü taraf istek sayısı 0 (D25). PDF önizlemesinin pdf.js dosyaları pakettedir; araç örnek PDF'i çevrimdışı açıp ilk sayfayı çizdirir (D64, 2026-12-29). Mağaza satın alması doğası gereği ağ ister. |
| K15 | Ödeme iptali, geri yükleme, çift bildirim | Kısmen | `storage_app_test.dart` K15 | Test sağlayıcısıyla başarı, iptal, bekleme, tekrar, iade; test yetkisi canlı derlemede reddedilir. Uygulama dinlemeden önce gelen bekleyen işlem ve mağaza istisnası `audit2_regression_test.dart` içinde sahte mağaza platformuyla test edildi (D42). Gerçek mağaza ürünü tanımlı olmadığından canlı akış çalıştırılamadı; sürüm derlemesi "ürün kurulmadı" gösterir. |
| K16 | Beş dil, Türkçe karakter, küçük ekran, büyük yazı | Kısmen | `l10n_theme_test.dart`, `widget_smoke_test.dart`, `screens_small_test.dart` (ana ekran, gizlilik ve beş proje sekmesi dahil), `acceptance_extra_test.dart` K16 | Beş dilde anahtar ve yer tutucu eşleşmesi, tema kontrastı ≥ 4,5, piksel yazı tipinde TR/DE/ES/PT harfleri, PDF yazı tipinde tüm semboller. 320 × 568 ekranda 2× yazıyla ana ekran, proje ekranının beş sekmesi, kurulum, envanter, metin ve ayarlar ekranları taşmadan açılır (bu testler üç taşma hatası buldu, düzeltildi). Kırpma ekranı 320 × 568/2× yazı/Almanca ile test edildi ("İleri" düğmesi ekranda kalır, D27). Öykünücüde çok yer tutuculu metinlerde parametre sırası hatası bulundu ("40 × 60" yerine "60 × 40"); ARB meta verisiyle düzeltildi ve tüm çok yer tutuculu anahtarlar için regresyon testi eklendi. TalkBack öykünücüde açıldı, dokunarak keşifte öğeleri odaklıyor; tam sesli tur yapılmadı. Erişilebilirlik ağacı denetimiyle renk kutularına iplik etiketi, iplik menülerine ipucu eklendi, yinelenen logo ve ilerleme halkası etiketleri kaldırıldı, telefonda klavye ipucu gizlendi; desen görünümüne imleç eylemleri ve hücre okuması eklendi (D41, `audit2_regression_test.dart`; gerçek TalkBack ile denenmedi); anlam etiketleri widget testlerinde ve uiautomator dökümünde kontrol edildi. |
| K17 | 500 × 500, 120 renk, iptal, yeniden üret | Kısmen | `performance_test.dart`, `integration_test/k17_device_test.dart`, `acceptance_extra_test.dart` K17 | Masaüstü VM: üç mod 3,1 sn. Android öykünücüsü (profil, ayrı Isolate): 5,9 sn, bellek tepe 219 MB (RSS), iptalden sonra yeni 200 × 200 iş 0,9 sn; iptal edilen eski iş yeni işi ezmez. 500 × 500 desende yakınlaştırma build p50 2,3 ms. Gerçek telefonda ve gerçek GPU ile ölçülmedi (öykünücü raster süresi yazılımsal GPU nedeniyle temsil edici değil). Ayrıntı: [PERFORMANCE.md](PERFORMANCE.md). |
| K18 | Alan sürükle, renk odağı açık/kapalı, tek geri alma | Geçti | `comfort_test.dart`, `comfort_widget_test.dart` K18 | Yalnız alandaki uygun hücreler işaretlenir, boş hücre işaretlenmez. İkinci parmak seçimi iptal eder; desen dışına taşan sürükleme kenarda kalır. |
| K19 | Üç öbek varken "sonraki öbek" | Geçti | `comfort_test.dart` K19 | Sırayla gezer, başa döner, kalan yoksa düğme kapalı. 500 × 500 desende de denendi. |
| K20 | Süre tutma, hız, açık unutulan sayaç | Geçti | `comfort_test.dart` K20 | 100 ilmek / 30 dakika → 200 ilmek/saat; son işaretten 60 dakika sonrası sayılmaz. Bozuk günlük alanı projeyi açılmaz hale getirmez. |
| K21 | Rengi boş bırak, geri al, yedekle, geri yükle | Geçti | `comfort_test.dart` K21 | İşaretli desende yeni revizyon açılır; boşalan hücre tamamlanmış sayılmaz. |
| K22 | Fotoğraf ayarı 0/0/0 ve farklı değerler | Geçti | `comfort_test.dart` K22 | 0/0/0 çıktısı ayarsız çıktıyla birebir aynı; K03 bozulmadı. Isolate ve web yolu aynı sonucu verir. |
| K23 | Görsel: işlenmiş, kasnak, ilerleme | Geçti | `comfort_widget_test.dart` K23 | PNG açılıp piksel piksel denetlendi: oran, kenar payı, kesilmeyen halka. Çizim işlevi fotoğrafı ve proje adını hiç almaz. Telefonda paylaşım sayfasıyla denenmedi. |
| K24 | Cetvel, yakın ve uzak | Geçti | `comfort_widget_test.dart` K24 | Cetvelden başlayan dokunuş işaretlemez, kaydırır; sığdırma cetvelin altında hücre bırakmaz. |
| K25 | İplik listesi CSV olarak çıkar ve geri gelir | Geçti | `comfort_test.dart` K25 | Kod, renk, "elimde var", miktar, çile ve fiyat aynen döner; eski dosyalar aynen okunur. |
| K26 | 300 yedeksiz ilmek, "sonra", yedek | Geçti | `comfort_test.dart`, `comfort_widget_test.dart` K26 | 320 × 568, 2× yazı ve Almanca ile de denendi. |
| K27 | İşle ekranında ekran açık kalır, 15 dakikada bırakır | Kısmen | `comfort_widget_test.dart` K27 | Ne zaman istenip bırakıldığı sahte kanalla test edildi. Android, iOS ve tarayıcı tarafındaki gerçek ekran davranışı cihazda denenmedi. |
| K28 | Bütün projeleri tek dosyada yedekle, yeni cihazda geri yükle | Geçti | `backup_all_test.dart` K28 | Desen, işaret, durum, tarih, fotoğraf ve iplik listesi aynen döner. 20 proje (200 × 200, üçer revizyon): 2 sn ve 9 MB, fotoğraflı 6 sn ve 38 MB (Windows, test ortamı). Telefonda ölçülmedi. |
| K29 | Toplu yedekte bozuk parça, ücretsiz sınır, dolu depolama, ikinci kez açma | Geçti | `backup_all_test.dart` K29 | Sağlam projeler gelir, gelmeyenin adı yazılır, cihazdakiler değişmez. Ekranlar 320 × 568, 2× yazı ve Almanca ile denendi. |
| K30 | İpliği bırak, işle, geri al, yeniden aç, yedekle | Geçti | `parking_test.dart` K30 | İşaret işlenen ilmekte kalkar, geri alınca döner; her yakınlaştırmada görünür ve komşu sembolü örtmez (20 pikselden küçük hücrede iğne komşu hücrelerin üstünde durur). 320 × 568, 2× yazı ve Almanca ile, tam ekranda da denendi. |
| K31 | Kırpmak yerine boşluk ekle; "bu ölçüyü aşma" iki eksende | Geçti | `padding_test.dart` K31 | Fotoğrafın her pikseli kalır ve esnemez; boş bırakılan kenar işlenmez, dolgu tek renktir, yerleşim yeniden açılınca geri gelir. 13 × 18 cm çerçevede 2:3 fotoğraf 66 × 99 ilmek olur (14 count). 320 × 568, 2× yazı ve Almanca ile de denendi. İki parmakla küçültme gerçek telefonda denenmedi. |
| K32 | Çerçeve ölçüsünü yaz ya da listeden seç; desen ona sığar | Geçti | `frame_size_test.dart` K32 | 18 × 13 cm çerçeve: 11 count kumaşta 77 × 56, 14 count kumaşta 99 × 71 ilmek; 5 × 7 inç: 70 × 98. Ölçü projede saklanır, kırpma aynı ölçü ve kadrajla açılır, elle değiştirilen boyut korunur. Yanlış değer söylenir. 320 × 568, 2× yazı, Almanca ve ekran klavyesi açıkken de denendi. Gerçek telefonda denenmedi. |
| K33 | İşleme sırası ve günü saklanır (ilerleme videosunun verisi) | Geçti | `stitch_order_test.dart` K33 | Zorla kapatma, kaydetme, yeniden açma, düzenleme, aynı boyutta yeniden üretme, kontrol noktası ve yedek sırayı değiştirmez. Geri alınan ilmek eski yerine döner, yeniden işlenen sona geçer. 60 rastgele senaryoda sade bir günlükle aynı sonuç; 4000 bozuk kayıtta hata yok. |
| K34 | İlerleme videosu: izleme, sarma, kaydetme; ücretsiz ve Pro; vazgeçme; kodlayıcı yok | Kısmen | `film_test.dart`, `film_screen_test.dart` K34, `tool/web_video_check.dart` | İlmekler işlenme sırasıyla belirir, sırası bilinmeyen baştan durur, işlenmemiş görünmez. Ekranlar 320 × 568 ve 2× yazıyla beş dilde denendi. Chrome'da iki biçim de üretildi ve oynatıldı: 6 sn, 720 × 720 288 KB ve 1080 × 1920 510 KB; dört andaki kare çizilmesi gerekenle karşılaştırıldı (ortalama fark 255'te en çok 3). Derlenmiş web uygulamasında kullanıcı yolu da denendi: örnek proje, satır işaretleme, izleme, iki biçimi kaydetme, uzun videoda Pro teklifi. Android öykünücüsünde (API 35) ve iPhone simülatöründe telefonun kendi kodlayıcısı iki biçimi de üretti; dosyalar Chrome'da aynı ölçüyle denetlendi (ortalama fark en çok 3). Vazgeçme ve hatadan sonra geçici dosya kalmadı (`integration_test/film_device_test.dart`). Gerçek telefonda denenmedi. |
| K35 | Bitmiş işi çerçevede ve odada gör: ölçüler, karton, renkler; kaydet ve paylaş | Geçti | `framed_test.dart` K35 | Oranlar çizilen resmin piksellerinden ölçüldü: iş, 10 cm kupa ve 200 cm kanepe aynı ölçekte. Projede yazılan çerçeve kendiliğinden seçilir, desenin sığmadığı ölçü gösterilmez, kartona yer yoksa nedeni yazar. 1 × 1'den 500 × 500 ilmeğe kadar çizildi; 320 × 568 ve 2× yazıyla beş dilde denendi. Derlenmiş web uygulamasında örnek projeyle baştan sona denendi: kaydedilen 2048 × 2048 PNG ekrandakiyle aynı. iPhone simülatöründe (iPhone 17 Pro) ve Android öykünücüsünde (API 35, 2026-12-31) duman testinin bir adımı olarak geçti; gerçek telefonda denenmedi. |
| K36 | Toplu iplik girişi: renge dokunma, kod listesi ve aralık, tablodan yapıştırma, kendi markası, ücretsiz sınır, geri alma | Geçti | `bulk_threads_test.dart` K36 | Yazım farkları, aralıklar, baştaki sıfırın ayırdığı kodlar ve katalogdaki 367 kodun tümü denendi. Sınır aşılacaksa hiçbir kayıt yazılmaz; art arda gelen istekler de sınırı aşmaz. Rengi bilinmeyen kod listeye girmez, bulunamayan kod kutuda kalır ve nedeni yazar. 320 × 568 ve 2× yazıyla beş dilde denendi. Derlenmiş web uygulamasında baştan sona denendi: kod yazma, dokunma, kendi markası, renk seçme ve sayfa yenilenince kayıtların durması. iPhone simülatöründe ve Android öykünücüsünde duman testinin bir adımı olarak geçti (2026-12-31); gerçek telefonda denenmedi. |
| K37 | Portre şablonu: beş biçim, ad ve tarih, süs, çizgi; üç palet; dolgu; kısa ve uzun yazı; kırpmayı yeniden açma, yazıyı düzeltme | Geçti | `portrait_test.dart` K37 | Biçimler 33 × 90'dan 150 × 100 ilmeğe kadar simetrik ve beklenen alanda. Yazı, süs ve çizgi tek iplik; renk sınırına, "elimdekilerle" ve ekonomik kurallara uyar. Sığmayan yazı eksik işlenmez, gereken boyut tek dokunuşla ayarlanır, ücretsiz sınıra indirince de eksik yazıyla kayıt yapılmaz. Şablonsuz çıktı değişmedi. 320 × 568 ve 2× yazıyla beş dilde denendi. Derlenmiş web uygulamasında baştan sona denendi: fotoğraf seçme, şablon, proje, sayfa yenileme, yazıyı düzeltme. iPhone simülatöründe ve Android öykünücüsünde duman testinin bir adımı olarak geçti (2026-12-31); gerçek telefonda denenmedi. |
| K38 | Hazır desenler: beş paket, ücretsiz örnek, kilitli desenin önizlemesi; isim ve tarih; ipliklere çevirme; paketi satın al, iptal et, geri yükle, iade et; tarayıcı | Kısmen | `designs_test.dart` K38 | 40 desenin hepsi en çok 60 × 60 ilmek, kullanılmayan rengi yok, beş dilde adı var. Yazı hiçbir ilmeğin üstüne binmez; sığmayan kelime ve desteklenmeyen karakterde proje oluşturulamaz ve nedeni yazar. Paket yalnız kendi desenlerini açar, Pro ve paket birbirini açmaz, önceki sürümün Pro kaydı okunur. Satın alma, iptal, geri yükleme ve iade test sağlayıcısıyla denendi. 320 × 568 ve 2× yazıyla beş dilde denendi. Derlenmiş web uygulamasında baştan sona denendi: kilitli desen, mağaza yok açıklaması, isim ve tarih ekleme, proje, sayfa yenileme. iPhone simülatöründe ve Android öykünücüsünde duman testinin bir adımı olarak geçti (2026-12-31). Gerçek mağazada (ürünler tanımlı değil) ve gerçek telefonda denenmedi. |
| K39 | Eski sürümün verisi yeni sürümde: veri dosyası, günlükte kalan işaretler, yedekler, yeniden üretim | Geçti | `upgrade_test.dart` K39 | Veri, sürümün kendi koduyla üretildi: 24 Aralık (`3f90467`) ve 31 Aralık 2026. Projeler, revizyonlar, kontrol noktaları, fotoğraf, iplikler, ayarlar ve Pro aynı okunur; işlemeye devam edilip kapatılınca kayıp yok. Kayıtlı fotoğraf ve ayarlardan birebir aynı desen çıkar. Tek ve toplu yedekler geri yüklenir; ana ekran ve bütün sekmeler açılır. Tarayıcıdaki eski veri (IndexedDB, aynı kayıt biçimi) ayrıca denenmedi. |

## Uçtan uca akış

Örnek görsel → desen → PDF → işaretleme → yeniden açma zinciri bileşen düzeyinde test edildi: örnek proje motorla üretilir (`createSample`), PDF aynı revizyondan üretilir, işaretler olay günlüğüne yazılır ve yeniden açılışta geri gelir, yedek dışa/içe aktarılır. Proje ekranının beş sekmesi widget testinde hatasız açılır.

**Cihazda tam ücretsiz akış (2026-12-18, Android öykünücüsü API 35, sürüm APK'sı, uçak modu açık):** sistem fotoğraf seçicisinden fotoğraf (izin istemeden) → kırpma → kumaş ve boyut (üç seçenek karşılaştırması) → 60 × 45 / 11 renk proje → düzenle sekmesinde boyama → işle sekmesinde 52 hücre işaretleme → yedeği İndirilenler'e dışa aktarma (sistem kaydetme penceresi) → ana ekrandan geri yükleme (kopya; ücretsiz sürümde tek etkin proje sınırı nedeniyle arşive alınır, boyamalar ve işaretler eksiksiz) → PDF önizleme (6 sayfa, düzenlemeler yansımış) → zorla kapatma ve yeniden açma (ilerleme ve son yedek tarihi korunur). Hepsi ağ olmadan çalıştı.

**Bu turda cihazda bulunan ve düzeltilen hatalar** (her biri için eski kodda başarısız olan regresyon testi eklendi):

- Kırpma ekranında fotoğraf görünmüyordu: çerçeve görsele tam eşitken kayan nokta yuvarlaması `double.clamp` sınırlarını ters çevirip hata fırlatıyordu (ekran boyutuna bağlı; 1080 × 2400 öykünücüde ve 1440 × 3120 testte). `clampSpan` ile düzeltildi; kırpma ekranı altı ekran boyutu, iki yön, tüm oranlar ve döndürmede test edilir.
- Düzenlemede sürüklemenin ilk 2–3 hücresi boyanmıyordu: vuruş hazırlığı (ilk değişiklik noktası, gerekirse yeni revizyon) asenkrondu ve o sırada gelen dokunuşlar atılıyordu. Artık sıraya alınıp hazırlık bitince doğru revizyona uygulanıyor; parmak erken kalkarsa da kaydediliyor.
- Proje adı "1000000018" çıkıyordu: Android fotoğraf seçicisi dosya adı yerine medya kimliği veriyor. Sayısal/geçici adlar yerine varsayılan ad ("Desenim") önerilir.
- "1 revisions", "1 chart pages": ICU çoğul biçimine geçildi (EN/DE/ES/PT; Türkçede sayıdan sonra tekil).
- Desen görünümü `minScale` çok küçük desende büyük ekranda `maxScale`'i aşarsa yakınlaştırma hata verebilirdi; aynı yardımcıyla korundu.

**Kod denetiminde bulunan ve düzeltilen hatalar (2026-12-19).** Testleri `audit_regression_test.dart`, `audit2_regression_test.dart` ve `storage_failure_test.dart` dosyalarında:

- Veri kaybı: silinen proje ekran kapanırken geri yazılıyordu; 57'den fazla revizyonlu yedek geri yüklenemiyordu; hızlı art arda düzenlemelerde dokunuş kaybolabiliyordu; kayıt hatası (depolama dolu) bildirilmiyordu; yarıda kalan yazımdan sonraki ilk kayıt kaybolabiliyor, başlığı bozuk veri dosyası sessizce siliniyordu (D33, D39, D40).
- Yanlış sonuç: iptalden sonra eski desen yeni ayarlarla kaydedilebiliyordu; birleştirme geri alınınca önce/sonra karşılaştırması bozuluyordu; revizyon değişince seçili renk yeni palette geçersiz sıraya düşebiliyordu; bilinmeyen stok "alınacak bir şey yok" sayılıyordu (D32, D34, D37).
- Takılma: üretim isolate'i beklenmedik biçimde ölürse ekran sonsuza dek bekliyordu; mağaza hatası ödeme ekranını kilitliyordu; önceki oturumdan kalan ödeme kaybolabiliyordu (D42).
- Görünüm ve erişilebilirlik: işaretlemeden sonra "Geri al" düğmesi bir sonraki çizime kadar gri kalıyordu (öykünücüde görüldü); desen ekranın dışına kaydırılabiliyordu; TalkBack'te çift dokunma hep sol üst hücreyi değiştiriyordu; klavyeyle odaklanan yakınlaştırma düğmesinde boşluk tuşu düğme yerine hücreyi işaretliyordu; 500 × 500 desenin PDF kapak haritası sayfadan taşıyordu (D41).

**Yayın hazırlığında bulunan ve düzeltilen sorunlar (2026-12-20).** Ekran görüntüleri gerçek bileşenlerden üretilirken ve 31 örnekli motor denemesinde:

- Kurulum ekranındaki seçenek kartlarında desenin üstünde ve altında yarım ekranlık boşluk kalıyordu.
- Önizleme sekmesinde işlenmiş hücrelerin rengi işaret katmanı yüzünden farklı görünüyordu (D49).
- Demo renk adları her dilde İngilizce çıkıyordu; Portekizce metinlerde iki hitap biçimi karışmıştı (D48).
- Demo katalogda mat ve pastel ton azdı; ortalama renk farkı yaklaşık %30 düşürüldü (D46, [ENGINE_EVAL.md](ENGINE_EVAL.md)).
- İçe aktarılan CSV listesi "Ayrıntılı" seçenekte kullanılmıyordu (D47). Testleri `release_test.dart` içinde.
- CSV içe aktarma bildirimi kendiliğinden kapanmıyor, sonraki ekranlara taşınıp seçeneklerin üstünü örtüyordu (öykünücüde görüldü). Ücretsiz sınır yüzünden alınmayan satırlar artık bildirimde yazıyor.
- Listede iplik varken hiçbiri "elimde var" değilse "listen boş" deniyordu.

**Şartnameye karşı bağımsız denetim (2026-12-29).** Şartname üç ayrı okumayla koda karşı baştan denetlendi (motor ve iplik; PDF, ilerleme ve yedek; satın alma, akış ve çeviriler). Her bulgu kodda doğrulandı; düzeltilenlerin testleri `audit3_regression_test.dart` ve `stroke_test.dart` içinde, her biri eski kodda başarısız:

- Veri kaybı: uygulama yeniden başlatıldıktan sonraki ilk işaretler çökme olursa geri gelmiyordu (D59). İki parmakla yakınlaştırmadan sonra kalan parmak, ilk dokunuş noktasından itibaren bir çizgiyi işaretliyordu.
- Satın alma: başarılı satın alma veya geri yüklemeden sonra ödeme sayfasıyla birlikte alttaki ekran da kapanıyordu. Arşivdeki proje ücretsiz sürümde işlenmeye devam edebiliyordu (D60). "Ücretsiz sınıra indir" sonrası iptal edilen üretimin ardından gelen ilk sonuç kendiliğinden kaydedilebiliyordu.
- Motor: elde iplik yokken "izin verilen yeni kod" 0 yapılınca üç seçenek birden hata veriyordu; isim/tarih deseninde temizlik harf noktalarını siliyordu; 1200 pikselden büyük saydam kenarlı görselde koyu çerçeve oluşuyordu (D61–D63).
- Web: PDF önizlemesi pdf.js dosyasını dış siteden indiriyordu; artık pakette (D64).
- Arayüz: uyarı kutusu yalnız renkle ayrılıyordu ve kontrastı 4,5'in altındaydı; sürgüler ekran okuyucuda aralığın yüzdesi olarak okunuyordu; geniş ekranda proje araçları sağdaydı; inç seçiliyken alışveriş ölçüsü cm yazıyordu (D67). ES/PT "yedekle" yerine "kopyala", TR klavye ipucu ve "Bende var/Elimde var" ikiliği düzeltildi.

Bilerek açık bırakılanlar: üretim sırasındaki temizliğin değiştirdiği ilmekler kurulum ekranında sayı olarak gösterilir, üst katman olarak değil; tek proje yedeğinde ilerleme çubuğu yok (toplu yedekte var); sürüm derlemesinde iade algılanmaz (D65).

**İşleme rahatlığı paketi (şartname v0.2, 2026-12-30).** E1–E14 eklendi (D68–D77). Testler `comfort_test.dart` ve `comfort_widget_test.dart` içinde. Bu turda bulunan ve düzeltilenler:

- Kasnak görünümünde sığdırma halkayı kesiyordu; ekran boyutu değişince desen yeniden sığmıyordu (D70).
- Toplu düzenleme veya geri almadan sonra küçük resim eski deseni gösteriyordu; karşılaştırma artık içerikle yapılır.
- Tam ekran araç çubuğu 320 piksel genişlikte 24 piksel taşıyordu.
- İşle ekranındaki kip seçicide yazılar farklı boyda kalabiliyordu (uzun olan tek başına küçülüyordu).
- Krem ve beyaz ilmekler işlenmiş görünümde gri tarama gibi duruyordu; alt ipin gölgesi azaltıldı.

**İlerleme videosu (E21, 2026-12-30).** Bu turda bulunan ve düzeltilenler:

- İlerleme çubuğunun zemini koyu yeşildi; biten kısım üstünde seçilmiyordu (toplu yedek ekranında da). Zemin artık nötr renktedir.
- Büyük yazıda "Desen bitti", "Projeyi sil" ve "Kaynak fotoğraf yok" pencerelerinin metni kesiliyordu; artık kaydırılır.
- Android'de H.264 kodlayıcısı, istenen boyutu desteklediğini bildirenler arasından seçilir; ilk kodlayıcı dikey 1080 × 1920'yi kabul etmeyebilir.
- Dosya hazır olduktan sonra, paylaşma penceresi açıkken de "Video hazırlanıyor" yazıyordu.
- Tarayıcı, kodlayıcısı olup olmadığını ilk soruda birkaç saniyede yanıtlıyor; bu sürede "Cihaza kaydet" nedensiz soluk duruyordu. Artık açıktır, kodlayıcı yoksa basınca nedeni yazar.
- iPhone'un paylaşma penceresindeki "Görüntüyü Kaydet" ve "Videoyu Kaydet", fotoğraf arşivine ekleme izninin metnini ister; metin yoksa sistem uygulamayı kapatır. Eksikti, beş dilde eklendi (görsel paylaşmayı da etkiliyordu). Paylaşma penceresi gerçek iPhone'da henüz denenmedi.

**Çerçeve ve duvar görünümü (E22, 2026-12-30).** Bu turda bulunan ve düzeltilenler:

- Kupanın ağzı 10 cm'nin üstüne taşıyordu; ekranda 10,7 cm çiziliyordu ve iş olduğundan küçük görünüyordu.
- Koyu kumaşta küçük ilmekler ızgara gibi titreşiyordu; artık iki kat büyük çizilip küçültülür.
- 320 piksel genişlikte ve 2× yazıda uzun seçeneklerin sonu kesiliyordu (Almanca "Passend zum Muster"); artık alt satıra iner.

**Toplu iplik girişi (E23, 2026-12-30).** Bu turda bulunan ve düzeltilenler:

- İşaretli rengin kodu koyu zemin üstünde okunmuyordu; işaret artık çerçeve ve onay simgesiyle gösterilir.
- "#310" renk sanılıp kod sessizce atılıyordu; yalnız altı haneli yazım renktir, kodu olmayan renk de kod olarak gösterilir.
- Tablodan yapıştırılan satırda adın içindeki sayı ("Gri 2") ayrı bir kod sanılıyordu; sekmeyle ayrılmış satırlar artık sütun sütun okunur.
- İplik bilgisi, miktar ve yeniden adlandırma pencereleri kapanırken yazı kutusunun denetleyicisi erken bırakılıyordu (hata ayıklama sürümünde istisna).
- Malzemeler sekmesinden "elimde" denen, katalogda olmayan ipliğin rengi kayda geçmiyordu.
- 320 piksel genişlikte ve 2× yazıda "Katalogdan ekle" düğmesinin yazısı kesiliyordu (Almanca).

**Portre şablonu (E24, 2026-12-31).** Bu turda bulunan ve düzeltilenler:

- Kurulum ekranındaki "Pro önizleme" etiketi 320 piksel genişlikte ve 2× yazıda satırdan taşıyordu; artık alt satıra iner (şablondan bağımsız, eski hata).
- "Uygula" düğmesi yazıyı kutudan değil son çizilen kareden alıyordu.
- Çiçek süsü sağlık haçına benziyordu; lale olarak yeniden çizildi.

**Cihazda denenenler (2026-12-20, Android öykünücüsü API 35, sürüm APK):** uyarlamalı simge ve açılış ekranı, sistem dosya seçicisinden CSV içe aktarma, geri alma ve bildirimin kendiliğinden kapanması, 15 renklik kendi listesinden desen üretimi, gizlilik ekranı, fotoğraf seçici → kırpma → üç seçenek, örnek proje, PDF önizleme (renk değeri sütunu dahil).

## Platform farkları

| Konu | Android / iOS | Web |
| --- | --- | --- |
| Motor | Ayrı Isolate, iptalde öldürülür | Ana iş parçacığında aşamalı, kooperatif iptal (D22) |
| Depolama | sembast dosyası (uygulama destek klasörü) | IndexedDB; tarayıcı verisi silinebilir uyarısı ana ekranda |
| Satın alma | Mağaza (sürüm) / test sağlayıcısı (debug) | Yok; Pro ve desen paketleri önizlenir, satın alınamaz. Her paketin ücretsiz deseni kullanılır |
| Paylaşım | Sistem paylaşım sayfası | Dosya indirme |
| PDF önizleme | `Printing.raster` | `Printing.raster` (pdf.js); kullanılamazsa kaydetme seçeneği |
| Ağsız açılış | Paket içinde, ağ gerekmez | İlk açılış ağ ister; sonra `kanavella_sw.js` önbelleğinden açılır |
| Yazı tipi yedeği | Sistem yazı tipleri | Yalnız paketteki Noto Sans; emoji/CJK gibi paket dışı karakterler için yedek yazı tipi indirilmez (kutucuk görünebilir) |
| Kenar hareketi | Android geri hareketi payı desen sığdırmasında boş bırakılır | Yok |
| Ekranı açık tutma | Android pencere bayrağı, iOS `isIdleTimerDisabled` | Screen Wake Lock; desteklemeyen tarayıcıda etkisiz |
| İlerleme videosu | Android MediaCodec ve MediaMuxer, iOS AVAssetWriter; kare işleme arka plan kuyruğunda | WebCodecs ve uygulamanın MP4 paketi; H.264 kodlayamayan tarayıcıda video yalnız izlenir ve nedeni yazar |

## Derleme durumu

| Hedef | Durum |
| --- | --- |
| Web (`flutter build web --release`) | Başarılı (son: 2026-12-30); wasm ön kontrolü de geçti; başsız Chrome çevrimdışı kontrolü geçti (üçüncü taraf istek 0) |
| Android (`flutter build apk --debug`) | Başarılı (son: 2026-12-30); API 35 öykünücüsünde K09, K14 ve temel akış 2026-12-20'de denendi. GitHub'daki öykünücüde duman testi (çerçeve görünümü, toplu iplik girişi, portre şablonu ve hazır desenler dahil) ve ilerleme videosu geçti (son: 2026-12-31, `android-emulator.yml`) |
| Android sürüm APK (`flutter build apk --release`) | Başarılı (AOT + R8, 68 MB, üç işlemci mimarisi; mağaza telefona yalnız birini indirir); anahtar yoksa debug anahtarıyla imzalı. Öykünücüde tam akış denendi |
| Android mağaza sürümü (AAB) | Başarılı; imza hattı geçici anahtarla denendi ve doğrulandı. Gerçek yükleme anahtarı yok |
| Temiz ortam (GitHub Actions, 2026-12-23) | Linux: biçim, analiz, tüm testler, yayın denetimi ve web derlemesi her gönderimde geçiyor; sürüm APK'sı ve AAB derlendi (`android-apk.yml`). macOS: imzasız iOS derlemesi, iPhone ve iPad simülatöründe duman testi geçti |
| iOS | İmzasız sürüm derlemesi, analiz ve testler GitHub macOS sunucusunda geçti (son: 2026-12-30). iPhone simülatöründe gerçek eklentilerle uçtan uca akış ve ilerleme videosu geçti (son: 2026-12-30, `integration_test/app_smoke_test.dart`, `film_device_test.dart`): örnek proje üretimi, sekmeler, PDF önizleme (`Printing.raster`), gizlilik ekranı, isim/tarih deseni, veritabanı. Fotoğraf seçici, paylaşım sayfası ve mağaza ödemesi sistem arayüzü olduğu için denenmedi; gerçek iPhone ve Apple hesabı gerekir. 2026-12-30'da eklenen ekranı açık tutma kodu (Swift) bu derlemede derlendi; iPhone'da davranışı denenmedi. |

## Şartname §12 tamamlanma listesi

| Madde | Durum |
| --- | --- |
| Çalışan kaynak, örnek proje, özgün demo kataloğu, kaynak/izin tablosu | Tamam (`samples/`, README) |
| README, kurulum ve derleme komutları, bağımlılıklar ve lisanslar | Tamam |
| K01–K39 raporu ve platform farkları | Tamam (bu belge). K15, K16, K17, K27, K34, K38 "Kısmen": gerçek mağaza, ekran okuyucuyla tam tur ve gerçek telefon gerekir |
| Android, iOS, web gerçek derleme durumu | Tamam; iOS imzasız derlendi ve simülatörde denendi; gerçek iPhone'da denenmedi |
| Üretim kataloğunda doğrulanmamış gerçek renk kodu veya demo satın alma yok | Tamam: yalnız "DEMO" etiketli özgün renkler; sürüm derlemesinde test satın alması kabul edilmez |
| Harici yedek, uygulama kapanması, çevrimdışı kullanım, ücretsiz tam akış | Tamam (öykünücüde) |
| Yayından önce ad, gizlilik metni, ikon, fiyat, fiziksel numune, PDF baskısı | Gizlilik metni ve ikonlar hazır; kalanı kişinin yapması gerekir ([RELEASE.md](RELEASE.md)) |
