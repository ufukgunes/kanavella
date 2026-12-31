# Mağaza beyanları

Yanıtlar uygulamanın 1.0.0 sürümündeki davranışına göredir; yeni bir paket veya ağ özelliği eklenirse gözden geçirilmelidir. Beyanların doğruluğundan yayınlayan hesap sorumludur.

## Google Play: Veri güvenliği

| Soru | Yanıt | Dayanak |
| --- | --- | --- |
| Uygulama zorunlu kullanıcı verisi türlerinden herhangi birini topluyor veya paylaşıyor mu? | Hayır | Geliştiriciye giden hiçbir istek yok. Fotoğraf, desen, envanter ve ayarlar cihazda kalır. Kullanıcının kendi başlattığı paylaşım "toplama" sayılmaz. |
| Satın alma geçmişi | Toplanmıyor | Ödemeyi Google Play işler. İşlem numarası yalnız cihazda saklanır. |
| Veriler aktarım sırasında şifreleniyor mu? / Silme isteği | Sorulmaz (veri toplanmıyor) | Kullanıcı projeyi veya uygulamayı silerek verisini siler. |

İzinler (birleştirilmiş sürüm bildirimi): `com.android.vending.BILLING`, `INTERNET`, `ACCESS_NETWORK_STATE`; üçü de Play Faturalandırma kitaplığından gelir. Fotoğraflar sistem seçicisiyle alınır; `READ_MEDIA_IMAGES` istenmez.

## Google Play: diğer formlar

| Form | Yanıt |
| --- | --- |
| Gizlilik politikası adresi | Yayınlanan `privacy.html` adresi |
| Reklam | Yok |
| Uygulama erişimi | Tüm işlevler giriş yapmadan açılır; Pro özellikleri satın almayla açılır |
| Hedef kitle | 13+ / 16+ / 18+ (çocuklara yönelik değil; "13 yaş altı" seçilmemeli) |
| İçerik derecelendirmesi (IARC) | Kategori: yardımcı program. Şiddet, cinsellik, kumar, uyuşturucu, dil: yok. Kullanıcılar arası iletişim, konum paylaşımı, herkese açık içerik: yok. Dijital satın alma: **var** |
| Haber / sağlık / finans / devlet uygulaması | Hayır |
| Reklam kimliği | Kullanılmıyor |
| Kategori | Sanat ve Tasarım |

## App Store Connect

| Alan | Yanıt |
| --- | --- |
| App Privacy | **Data Not Collected** (`PrivacyInfo.xcprivacy` ile aynı) |
| Takip (ATT) | Yok; izin penceresi gösterilmez |
| Yaş derecelendirmesi | Bütün içerik sorularına "None/No" |
| Birincil kategori / ikincil | Lifestyle / Graphics & Design |
| Şifreleme | Muaf; `ITSAppUsesNonExemptEncryption = false` |
| İçerik hakları | Üçüncü taraf içerik yok; satılan desenler özgündür (Noto Sans: SIL OFL 1.1) |

### App Review notu (İngilizce, yapıştırılabilir)

> Kanavella works without an account and without a server. To review it quickly: open "Try a sample" on the home screen, or "Choose a photo", pick a fabric count and tap "Use this option". The "Stitch" tab marks stitches and the "Share" tab exports a PDF. Kanavella Pro (kanavella_pro_lifetime) is a non-consumable purchase. It is offered only after the user selects a Pro-only action, for example a pattern wider than 60 stitches, and in Settings. Five design packs (kanavella_pack_pets, kanavella_pack_baby, kanavella_pack_wedding, kanavella_pack_flowers, kanavella_pack_folk) are also non-consumable: open "Ready-made designs" on the home screen, pick a design with a lock and tap "Unlock pack". The first design in each pack is free. All designs are our own work. "Restore purchases" is in Settings and on the purchase screens. The built-in thread colors are our own demo palette and are labelled as such; no third-party brand data is included.
