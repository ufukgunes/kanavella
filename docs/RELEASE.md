# Yayın kılavuzu

Kod tarafı yayına hazır durumda tutulur; bu belge yalnız hesap, anahtar, cihaz veya kişisel karar gerektiren adımları sırasıyla anlatır. Kalan engelleri görmek için:

```bash
dart run tool/release_check.dart
```

## 1. Yayından önce verilecek kararlar

| Karar | Durum | Nerede |
| --- | --- | --- |
| Ad ve marka uygunluğu ("Kanavella") | **Yapılmadı.** Türkiye (TÜRKPATENT), AB (EUIPO) ve ABD (USPTO) marka aramaları ile iki mağazada aynı/benzer ad araması gerekir. | Ad değişirse: `appTitle` (ARB), `AndroidManifest.xml`, `Info.plist`, `web/`, `store/listing/` |
| Destek iletişimi | Boş. Doluysa gizlilik metninde görünür; boşken metin mağaza sayfasına yönlendirir. | `lib/app/app_info.dart` → `kSupportContact`, ardından `dart run tool/make_privacy.dart` |
| Gizlilik politikası adresi | Sayfa hazır (`web/privacy.html`, beş dil). Barındırılacağı adres seçilmeli. | Play Console ve App Store Connect alanları |
| İplik kataloğu | Yalnız özgün demo renkleri var. DMC/Anchor tablosu ancak yazılı dağıtım izniyle eklenir. | `lib/catalog/` ve README kaynak tablosu |
| Fiyat | Başlangıç hipotezi: Pro TR 349,99 TL · ABD 12,99 USD · avro bölgesi 12,99 EUR · Birleşik Krallık 9,99 GBP. Her desen paketi 2,99 USD; öbür para birimleri konsolda belirlenir | Mağaza konsolları (uygulamada fiyat yazılı değildir) |

Gizlilik metni bir hukukçu tarafından onaylanmadı; yayınlayan kişi kendi ülkesinin kurallarına göre gözden geçirmelidir.

## 2. Android

### İmzalama anahtarı (bir kez)

```bash
keytool -genkeypair -v -keystore ../kanavella-upload.jks -alias upload -keyalg RSA -keysize 4096 -validity 10000
cp android/key.properties.example android/key.properties   # parolaları doldurun
```

- Anahtarı ve parolasını depo dışında, en az iki yerde saklayın. `key.properties`, `*.jks` ve `*.keystore` `.gitignore` içindedir.
- Play App Signing'i açık bırakın: kaybolan yükleme anahtarı Google desteğiyle yenilenebilir.
- `key.properties` yoksa derleme debug anahtarına döner ve uyarı yazar; o çıktı mağazaya yüklenemez.

### Deneme APK'sı (GitHub, `android-apk.yml`)

Telefona elle kurulan APK, mağaza anahtarıyla ilgisi olmayan sabit bir deneme anahtarıyla imzalanır. Böylece yeni APK eskisinin üstüne kurulur ve projeler silinmez. Anahtar yalnız deponun `ANDROID_TEST_KEYSTORE` gizli ayarında durur ve oradan geri okunamaz. Kaybolursa yenisi üretilir; o zaman telefondaki deneme kopyası bir kez kaldırılıp yeniden kurulur (önce projeleri yedekleyin).

```bash
keytool -genkeypair -keystore deneme.keystore -storetype PKCS12 -storepass android -alias androiddebugkey \
  -keyalg RSA -keysize 2048 -validity 10950 -dname "CN=Android Debug,O=Android,C=US"
base64 -w0 deneme.keystore | gh secret set ANDROID_TEST_KEYSTORE
keytool -list -v -keystore deneme.keystore -storepass android   # SHA256 satırı → android-apk.yml içindeki TEST_CERT (küçük harf, iki noktasız)
```

Mağazadan kurulan sürüm başka anahtarla imzalıdır: mağaza sürümüne geçerken deneme kopyası kaldırılır.

### Derleme ve yükleme

```bash
flutter test && flutter analyze
flutter build appbundle --release      # build/app/outputs/bundle/release/app-release.aab
```

1. Play Console'da uygulamayı oluşturun: paket `com.guneslabs.kanavella`, varsayılan dil İngilizce (ABD).
2. **Dahili test** kanalına AAB'yi yükleyin. Uygulama içi ürün ancak faturalandırma izinli bir sürüm yüklendikten sonra tanımlanabilir.
3. Tek seferlik ürünler, tür "yönetilen ürün / tek seferlik", etkin. Kimlikler koddakiyle birebir aynı olmalı:

   | Kimlik | Ürün |
   | --- | --- |
   | `kanavella_pro_lifetime` | Kanavella Pro |
   | `kanavella_pack_pets` | Evcil hayvanlar paketi |
   | `kanavella_pack_baby` | Bebek paketi |
   | `kanavella_pack_wedding` | Düğün paketi |
   | `kanavella_pack_flowers` | Çiçekler paketi |
   | `kanavella_pack_folk` | Geleneksel motifler paketi |

   Pro ve paketler ayrı satılır; biri diğerini açmaz (D90). Tanımlanmayan paket uygulamada görünür ama satın alınamaz.
4. Lisans test hesabı ekleyip [satın alma kontrol listesini](#4-satın-alma-kontrol-listesi) uygulayın.
5. Mağaza kaydı: metinler `store/listing/play/<dil>/`, simge `store/play/icon-512.png`, öne çıkan görsel ve ekran görüntüleri `store/screenshots/<dil>/` (yeniden üretmek için `flutter test tool/store_screenshots.dart`).
6. Veri güvenliği, içerik derecelendirmesi ve hedef kitle yanıtları: [store/DECLARATIONS.md](../store/DECLARATIONS.md).
7. Yeni kişisel geliştirici hesapları üretim erişiminden önce kapalı test şartına tabi olabilir; güncel şartı konsolda kontrol edin.

## 3. iOS (macOS gerekir)

İmzasız derleme GitHub macOS sunucusunda geçti (2026-12-20); iPhone simülatöründe ana akış geçti (2026-12-23). Uygulama henüz **gerçek iPhone'da çalıştırılmadı**: fotoğraf seçici, paylaşım sayfası ve satın alma ilk TestFlight derlemesinde denenmeli.

```bash
flutter pub get
open ios/Runner.xcworkspace            # Signing & Capabilities → ekip seçin
flutter run -d <iphone>                # ilk gerçek cihaz denemesi
flutter build ipa --release
```

1. Bundle kimliği `com.guneslabs.kanavella`. App Store Connect'te aynı kimlikle kayıt açın.
2. `Runner` hedefinin "Copy Bundle Resources" listesinde `PrivacyInfo.xcprivacy` ve `InfoPlist.strings` görünmeli; bu girdiler proje dosyasına elle yazıldı.
3. Ürünler: hepsi **Non-Consumable**, kimlikler §2'deki tabloyla aynı (Pro ve beş desen paketi). Her ürün için App Store Connect bir inceleme görüntüsü ister. "Satın alımları geri yükle" düğmesi Ayarlar ve ödeme ekranındadır.
4. Şifreleme sorusu: `ITSAppUsesNonExemptEncryption = false` (uygulama özel şifreleme kullanmaz).
5. Metinler `store/listing/ios/<dil>/`; App Privacy yanıtı "Data Not Collected" (bkz. [store/DECLARATIONS.md](../store/DECLARATIONS.md)).

### Mac olmadan (GitHub Actions)

Depo herkese açık olduğu sürece macOS sunucu süresi ücretsizdir. Üç iş akışı da elle başlatılır (Actions → iş akışı → Run workflow):

| İş akışı | İş | Gerekenler |
| --- | --- | --- |
| iOS derleme denetimi (`ios-build.yml`) | Analiz, testler, imzasız sürüm derlemesi | Yok |
| iOS simülatör denemesi (`ios-simulator.yml`) | Uygulamayı iPhone simülatöründe açar, `integration_test/app_smoke_test.dart` akışını çalıştırır, ilerleme videosunu iOS'un kodlayıcısıyla üretip denetler; ekran görüntüleri ve videolar "ios-screenshots" eki olarak indirilir | Yok |
| iOS TestFlight (`ios-testflight.yml`) | İmzalı derleme ve App Store Connect'e yükleme | Apple geliştirici hesabı, App Store Connect API anahtarı ve dört gizli değer (dosyanın başında). **Henüz denenmedi.** |

arm64 macOS sunucusu 15 dakika içinde bulunamazsa iş "not acquired" hatasıyla iptal olur; "runner" seçeneğinde `macos-15-intel` seçilerek yeniden başlatılabilir.

TestFlight'a yüklenen derleme, App Store Connect'te iç test grubuna eklenip iPhone'daki TestFlight uygulamasıyla kurulur. Mağaza gönderimi (ekran görüntüleri, metinler, inceleme) App Store Connect'in web arayüzünden yapılır.

## 4. Satın alma kontrol listesi

Gerçek mağaza ürünü olmadığından bu adımlar hiç denenmedi.

- [ ] Fiyat mağazadan yerel para birimiyle geliyor.
- [ ] Satın alma → Pro açılıyor, uygulama kapatılıp açılınca duruyor.
- [ ] İptal ve reddedilen kart: açıklama görünüyor, proje duruyor.
- [ ] Bekleyen ödeme (Play "yavaş test kartı"): önce "bekleniyor", onaydan sonra Pro.
- [ ] Desen paketi: satın alınca yalnız o paketin desenleri açılıyor; Pro ve öbür paketler kilitli kalıyor. Uygulama kapatılıp açılınca duruyor.
- [ ] Uygulamayı silip yeniden kurma → "Satın alımları geri yükle" Pro'yu ve alınan bütün paketleri getiriyor.
- [ ] İade sonrası davranış: projeler ve işaretler duruyor, yeni Pro eylemleri kilitli. Not: mağazadaki iade uygulamaya kendiliğinden bildirilmez; sürüm derlemesinde Pro o cihazda açık kalır (D65). Kesin iptal istenirse sunucu doğrulaması eklenmelidir.

## 5. Web

```bash
flutter build web --release            # alt klasörde: --base-href /klasor/
dart run tool/web_offline_check.dart
dart run tool/web_video_check.dart     # ilerleme videosu: Chrome'un kodlayıcısı
```

`build/web` klasörünü herhangi bir statik barındırmaya koyun (HTTPS şart; service worker ister). `index.html`, `flutter_bootstrap.js` ve `kanavella_sw.js` için `Cache-Control: no-cache` verin. Gizlilik sayfası `/privacy.html` adresinde olur.

**GitHub Pages ile (ücretsiz).** Settings → Pages → Source: "GitHub Actions" seçin, ardından Actions → "Web yayını" (`web-pages.yml`) → Run workflow. Adresler `https://<kullanıcı>.github.io/kanavella/` ve `.../kanavella/privacy.html` olur; ikincisi mağazalardaki gizlilik politikası alanına yazılabilir. Pages önbellek başlıklarını değiştirmeye izin vermez (10 dakika); yeni sürüm açık sekmelerde en geç bir sonraki açılışta görünür. Bu iş akışı hiç çalıştırılmadı.

## 6. Fiziksel doğrulama

Otomatik testler bunların yerine geçmez.

- [ ] `samples/parrot-84x56.pdf` siyah beyaz yazıcıda A4'e %100 ölçekte basıldı; bütün semboller ayırt ediliyor, hücreler kare.
- [ ] 14 ct Aida'ya en az 40 × 40 ilmeklik örnek işlendi; ölçülen genişlik `sütun / 14 × 2,54` cm ile uyuşuyor.
- [ ] 18 ct (veya 11 ct) kumaşta ikinci örnek.
- [ ] Kullanılan iplik ölçülüp Ayarlar → İplik kullanımı kalibrasyonuyla karşılaştırıldı.
- [ ] Gerçek Android telefonda ve iPhone'da tam akış: fotoğraf → desen → işaretleme → zorla kapatma → PDF → yedek → geri yükleme.
- [ ] Aynı telefonlarda 60 saniyelik dikey ilerleme videosu kaydedildi; galeride ve bir mesajlaşma uygulamasında açılıyor, renkleri ekrandakiyle aynı. Hazırlama süresi not edildi.
- [ ] iPhone'da paylaşma penceresinden "Görüntüyü Kaydet" ve "Videoyu Kaydet" seçildi; izin metni uygulamanın dilinde ve dosya Fotoğraflar'da.
- [ ] TalkBack ve VoiceOver ile aynı akış.

## 7. Pilot

5 yeni başlayan ve 5 deneyimli kullanıcı, aynı üç görev: fotoğrafı dönüştür; iplik listesini yorumla; bir bölümü işaretleyip ertesi gün devam et. Kaydedilecekler: yardımsız ilk şemayı 5 dakikada alan kişi sayısı, kendi desenini işleyen kişi sayısı, bırakılan adım. Kişisel fotoğraf toplanmaz.

## 8. Her yeni sürümde

1. `pubspec.yaml` içindeki `version` (derleme numarası her yüklemede artar) ve `lib/app/app_info.dart` içindeki `kAppVersion`.
2. `store/listing/**/release_notes.txt` (beş dil).
3. `flutter test`, `flutter analyze`, `dart run tool/release_check.dart`.
4. `NAME=<sürüm>-<tarih> flutter test tool/upgrade_fixture.dart`: yayınlanan sürümün veri dosyası ve yedekleri `test/fixtures/upgrade/` altına eklenir. Eski klasörler değiştirilmez ve silinmez; `upgrade_test.dart` hepsini her gönderimde açar (K39).
