# Kanavella

Kanavella - fotoğraftan kanaviçeye

Fotoğraftan veya isim/tarih metninden kanaviçe (çarpı işi) deseni üreten, cihazda çalışan Flutter uygulaması. Android, iOS ve web hedeflenir. Hesap, reklam ve uzak fotoğraf işleme yoktur; fotoğraf, desen ve notlar cihazdan yalnız kullanıcı paylaşırsa çıkar.

Ürün şartnamesi (v0.2) bu depoda değildir · Karar günlüğü: [docs/DECISIONS.md](docs/DECISIONS.md) · Kabul testleri raporu: [docs/ACCEPTANCE.md](docs/ACCEPTANCE.md) · Performans: [docs/PERFORMANCE.md](docs/PERFORMANCE.md) · Motor denemesi: [docs/ENGINE_EVAL.md](docs/ENGINE_EVAL.md) · **Yayın: [docs/RELEASE.md](docs/RELEASE.md)**

## Kurulum

Gereken: Flutter 3.50.1 (Dart 3.14). Proje FVM ile geliştirildi.

```bash
fvm install 3.50.1          # veya PATH'e ~/fvm/versions/3.50.1/bin ekleyin
flutter pub get
flutter gen-l10n            # lib/l10n/gen/ çeviri sınıfları (pub get sonrası da otomatik üretilir)
```

Android için Android SDK + JDK 21, iOS için macOS + Xcode gerekir.

## Çalıştırma ve test

```bash
flutter run -d chrome            # web
flutter run -d <android-cihaz>   # Android
flutter test                     # birim ve bileşen testleri (K01–K39 kapsamı için docs/ACCEPTANCE.md)
flutter analyze
dart run tool/release_check.dart    # yayın öncesi denetim ve kalan dış işler
```

## Derleme

```bash
flutter build web --release                 # çıktı: build/web
dart run tool/web_offline_check.dart        # web: çevrimdışı açılış + üçüncü taraf isteği denetimi (Chrome gerekir)
dart run tool/web_video_check.dart          # web: ilerleme videosunu Chrome'da üretir, oynatır, kare kare denetler
flutter drive --profile --driver=test_driver/integration_test.dart \
  --target=integration_test/k17_device_test.dart -d <cihaz>   # K17: cihazda süre, bellek, kare süreleri
flutter drive --driver=test_driver/integration_test.dart \
  --target=integration_test/film_device_test.dart -d <cihaz>  # K34: videoyu telefonun kodlayıcısıyla üretir (build/film/)
dart run tool/web_video_check.dart --dir=build/film           # telefonda üretilen videoyu Chrome'da denetler
flutter build apk --debug                   # çıktı: build/app/outputs/flutter-apk/app-debug.apk
flutter build appbundle --release           # mağaza sürümü; anahtar için docs/RELEASE.md
flutter build ipa                           # yalnız macOS + Xcode + Apple geliştirici hesabı
```

Sürüm (release) derlemesinde satın alma sağlayıcısı gerçek mağazadır (`in_app_purchase`); test sağlayıcısı (`FakePurchaseGateway`) yalnız debug/profile derlemelerinde etkindir ve test yetkileri sürüm derlemesinde kabul edilmez (D11).

**Web.** Ek bayrak gerekmez. Uygulama hiçbir üçüncü taraf sunucusuna istek göndermez: CanvasKit uygulamanın `canvaskit/` klasöründen, yazı tipleri paketten gelir (`web/flutter_bootstrap.js`). İlk açılıştan sonra kendi service worker'ı (`web/kanavella_sw.js`) uygulama dosyalarını önbelleğe alır ve uygulama ağ olmadan da açılır (D25). Sunucu `index.html` ve `flutter_bootstrap.js` dosyalarını yeniden doğrulamalı önbellekle (`Cache-Control: no-cache`) sunmalıdır. `tool/web_offline_check.dart` derlenmiş uygulamayı yerel sunucuyla başsız Chrome'da açar, sunucuyu kapatıp yeniden yükler ve başka siteye giden istek olup olmadığını raporlar.

**Gradle sorun giderme.** Disk dolduğu için yarıda kalan bir derlemeden sonra `IllegalArgumentException: ...transformed\output\jdkImage` hatası alınırsa çalışan Gradle daemon'ını durdurun (`android/gradlew --stop`) ve yeniden derleyin.

### Derleme durumu (2026-12-20, Windows 11, sürüm 1.0.0+1; web ve Android debug 2026-12-30'da yinelendi)

| Hedef | Sonuç |
| --- | --- |
| Web `flutter build web --release` | **Başarılı.** `tool/web_offline_check.dart`: sunucu kapatıldıktan sonra uygulama önbellekten açıldı, başka siteye istek 0. |
| Android `flutter build apk --release` | **Başarılı** (AOT + R8). Öykünücüde (API 35) denendi; duman testi ve ilerleme videosu GitHub'daki öykünücüde de geçti (son: 2026-12-31, `android-emulator.yml`). Anahtar yoksa debug anahtarıyla imzalanır. |
| Android `flutter build appbundle --release` | **Başarılı.** İmza hattı geçici bir anahtarla denendi (`jarsigner -verify` geçti); gerçek yükleme anahtarı henüz yok. targetSdk 36, 16 KB sayfa hizası uygun. |
| iOS | İmzasız sürüm derlemesi, analiz ve testler GitHub macOS sunucusunda geçti (son: 2026-12-30, `ios-build.yml`). iPhone simülatöründe uçtan uca akış geçti (son: 2026-12-30, `ios-simulator.yml`): ana ekran, örnek proje, sekmeler, PDF önizleme, gizlilik, isim/tarih deseni, ilerleme videosu. Gerçek iPhone'da, fotoğraf seçiciyle ve mağaza ödemesiyle denenmedi; imza için Apple hesabı gerekir. 2026-12-30'da eklenen ekranı açık tutma kodu (Swift) derlendi, iPhone'da denenmedi. |

### Araçlar

| Komut | İş |
| --- | --- |
| `dart run tool/release_check.dart` | Sürüm, kimlik, gizlilik, çeviri, mağaza metni ve görsel denetimi |
| `dart run tool/web_offline_check.dart` | Web derlemesinin çevrimdışı açılışı ve dışarıya istek denetimi |
| `dart run tool/web_video_check.dart` | İlerleme videosu: tarayıcının ürettiği ya da telefondan gelen (`--dir=`) dosyanın görüntü denetimi |
| `flutter test tool/store_screenshots.dart` | Beş dilde mağaza ekran görüntüleri ve öne çıkan görsel (`store/screenshots/`) |
| `NAME=<sürüm> flutter test tool/upgrade_fixture.dart` | Bu sürümün yazdığı veriyi yükseltme testine ekler (`test/fixtures/upgrade/`); her yayından önce bir kez |
| `dart run tool/make_privacy.dart` | `web/privacy.html` (uygulamadaki gizlilik metninden) |
| `dart run tool/engine_eval.dart` | 31 örnekli motor denemesi |
| `dart run tool/make_icons.dart` | Uygulama simgeleri ve açılış görselleri |
| `dart run tool/make_samples.dart` | `samples/` |

### GitHub iş akışları

| İş akışı | Ne zaman | İş |
| --- | --- | --- |
| Denetim (`ci.yml`) | Her gönderim ve çekme isteği | Biçim, analiz, testler, yayın denetimi, web derlemesi, web videosu denetimi (Linux) |
| iOS derleme denetimi (`ios-build.yml`) | Elle | İmzasız iOS sürüm derlemesi |
| iOS simülatör denemesi (`ios-simulator.yml`) | Elle | iPhone simülatöründe uçtan uca akış, ekran görüntüleri ve ilerleme videosu (iOS'un kodlayıcısı) |
| Android öykünücü denemesi (`android-emulator.yml`) | Elle; Android kodunu değiştiren çekme isteklerinde kendiliğinden | Öykünücüde ilerleme videosu (Android'in kodlayıcısı) ve uçtan uca akış |
| iOS TestFlight (`ios-testflight.yml`) | Elle | İmzalı derleme ve TestFlight'a yükleme; Apple hesabı ister, henüz denenmedi |
| Web yayını (`web-pages.yml`) | Elle | Web sürümü ve gizlilik sayfası GitHub Pages'e; henüz çalıştırılmadı |
| Android APK (`android-apk.yml`) | Elle | Sürüm APK'sı ve AAB; APK telefona elle kurulmak üzere ek olarak indirilir (sabit deneme anahtarıyla imzalı: yenisi eskisinin üstüne kurulur; mağaza ödemesi çalışmaz) |

Ayrıntılar: [docs/RELEASE.md](docs/RELEASE.md).

### Örnek proje

`samples/` klasöründe özgün papağan örneği: `parrot-84x56.pdf` (kapak, renk anahtarı, 6 şema sayfası), `parrot-84x56.kanavella` (ilk üç satırı işlenmiş yedek; uygulamada "Yedekten geri yükle" ile açılır) ve `parrot-84x56.png` önizleme. Yeniden üretmek için: `dart run tool/make_samples.dart`. Uygulama içinde aynı örnek ana ekrandaki "Örnek dene" ile oluşturulur. Uygulama simgeleri `dart run tool/make_icons.dart` ile özgün logodan üretilir.

## Mimari

| Katman | Klasör | İçerik |
| --- | --- | --- |
| Alan modeli | `lib/domain/` | Grid, iplik, proje/revizyon, ilerleme, işleme günlüğü ve sırası, ilerleme videosunun akışı, kumaş ve çerçeve hesapları, envanter, iplik kodu çözücü, iplik tahmini, erişim sınırları, yetki olayları, CSV |
| Desen motoru | `lib/pattern_engine/` | sRGB→Lab, CIEDE2000, alan ortalamalı örnekleme, k-means++, iplik eşleme, palet modları, dağınık ilmek temizliği, piksel yazı tipi, metin deseni, portre şablonu, görüntü girişi |
| Katalog | `lib/catalog/` | Özgün demo kataloğu (gerçek iplik kodu değildir) |
| Hazır desenler | `lib/designs/` | Beş pakette 40 özgün desen (kodla çizilir, resim dosyası yoktur), isim ve tarih yerleştirme, ipliklere çevirme |
| Depolama | `lib/storage/` | sembast veritabanı, ilerleme olay günlüğü, kontrol noktaları, `.kanavella` yedek biçimi (tek proje ve toplu) |
| Bağdaştırıcılar | `lib/adapters/` | PDF, dosya seç/kaydet/paylaş, satın alma (mağaza/test/yok), ekranı açık tutma, video kodlayıcı, motor çalıştırıcı (Isolate / web aşamalı) |
| Uygulama | `lib/app/` | AppController, ProjectController (işaretleme, düzenleme, geri alma, revizyonlar), tema, yerelleştirme |
| Görünüm | `lib/renderer/`, `lib/presentation/` | Desen çizici (atlas tabanlı sembol çizimi, cetvel, görsel dışa aktarma), çerçeve ve duvar görünümü, video kareleri, ekranlar ve bileşenler |

## Bağımlılıklar ve lisanslar

| Paket / varlık | Sürüm | Lisans | Kullanım |
| --- | --- | --- | --- |
| Flutter SDK, material_ui, flutter_localizations | 3.50.1 | BSD-3-Clause | Arayüz |
| image | 4.13.1 | MIT | JPEG/PNG/WebP çözme, EXIF yönü, PNG/JPEG kodlama |
| pdf | 3.13.1 | Apache-2.0 | PDF üretimi |
| printing | 5.15.1 | Apache-2.0 | PDF sayfalarını önizleme için rasterleştirme |
| pdf.js (pdfjs-dist) | 6.2.108 | Apache-2.0 (`web/pdfjs/LICENSE`) | Yalnız web: PDF önizlemesi; dış siteden indirilmesin diye pakette (D64) |
| file_picker | 13.6.3 | MIT | Dosya seçme ve kaydetme |
| share_plus | 13.3.1 | BSD-3-Clause | Sistem paylaşım sayfası |
| sembast / sembast_web | 3.10.3+1 / 2.4.7 | BSD-2-Clause | Yerel veritabanı (IndexedDB web'de) |
| archive | 4.7.1 | MIT | Yedek ZIP biçimi |
| crypto | — | BSD-3-Clause | Yedek bütünlük özetleri (SHA-256) |
| path_provider | — | BSD-3-Clause | Uygulama veri klasörü |
| in_app_purchase | — | BSD-3-Clause | Mağaza satın alması |
| intl | — | BSD-3-Clause | Sayı/tarih biçimleri |
| web | 1.1.2 | BSD-3-Clause | Yalnız web: ekranı açık tutma ve video kodlayıcı arayüzleri |
| Noto Sans (Regular, Bold) | — | SIL OFL 1.1 (`assets/fonts/OFL.txt`) | Arayüz ve PDF yazı tipi; web motoru indirme yapmasın diye `Roboto` adıyla da tanıtılır (D25) |
| flutter_test, integration_test (yalnız geliştirme) | 3.50.1 | BSD-3-Clause | Testler ve cihazda K17 ölçümü; uygulama paketine girmez |
| Piksel yazı tipi | — | Özgün (Kanavella) | İsim/tarih desenleri |
| Hazır desenler (5 paket, 40 desen) | — | Özgün, kodla çizilir (`lib/designs/`) | Desen paketleri |
| Örnek görseller (papağan, test deseni) | — | Özgün, kodla üretilir | Örnek projeler ve testler |

Tam lisans metinleri uygulamada Ayarlar → Açık kaynak lisansları ekranındadır.

## İplik kataloğu kaynak/lisans tablosu

| Katalog | Sürüm | Kaynak | Lisans | Renk sayısı | Durum |
| --- | --- | --- | --- | --- | --- |
| Kanavella Demo | demo-2 (2026-12-20) | Bu proje için üretilmiş özgün renkler (`lib/catalog/demo_catalog.dart`) | Özgün içerik, Kanavella ile dağıtılır | 367 | Her yerde "DEMO" olarak işaretlenir; satın alınabilir kod gibi listelenmez |
| DMC / Anchor vb. | — | — | Dağıtım hakkı belirsiz | — | **Eklenmedi.** Lisanslı katalog gelene kadar yalnız demo katalog ve kullanıcının kendi eklediği iplikler kullanılır |

Kullanıcılar kendi ipliklerini uygulamada kod ve renk yazarak (D88) ya da CSV ile içe aktararak (`brand, code, name, hex, lengthM, strands, unitPrice, currency`; isteğe bağlı `owned, stockM, separable`) ekleyip desenleri bu renklerle üretebilir (D47) ve listeyi miktarlarıyla birlikte dışa aktarabilir (D77); bu veriler yalnız cihazda kalır.

## Engellenen / dış girdi bekleyen işler

- **Gerçek iplik kataloğu:** Dağıtım hakkı olan bir DMC/Anchor tablosu sağlanmadı. Demo katalog yerinde; lisanslı veri `ThreadCatalog` olarak eklenip `AppController.catalog` üzerinden bağlanabilir.
- **Mağaza ürünleri:** `kanavella_pro_lifetime` ve beş desen paketi (`kanavella_pack_*`, RELEASE.md §2) Google Play Console ve App Store Connect'te tanımlanmadı. Sürüm derlemesi ürün bulamazsa "mağaza ürünü henüz tanımlı değil" durumunu gösterir ve satın alma yapmaz.
- **İmzalama:** Android yükleme anahtarı (`android/key.properties`) ve iOS sertifikası yok. Hat hazır ve denendi; anahtarı yayınlayan kişi üretir (RELEASE.md §2).
- **iOS imzası ve gerçek cihaz:** İmzasız derleme ve simülatör akışı GitHub macOS sunucusunda geçti; imzalı sürüm için Apple geliştirici hesabı gerekir, gerçek iPhone'da denenmedi (RELEASE.md §3).
- **Saha doğrulaması:** Ad/marka araması, gerçek telefon, TalkBack/VoiceOver, siyah beyaz baskı ve işlenmiş numune yapılmadı (RELEASE.md §1, §6).
- **Web satın alma:** Web'de mağaza yok; Pro özellikleri önizlenebilir, satın alma yapılamaz (D11).
