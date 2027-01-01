/// Sürüm ve yayın bilgileri. Saf Dart: araçlar (tool/) da okur.
library;

/// pubspec.yaml `version` alanının derleme numarasız hali (test eşitliği denetler).
const kAppVersion = '1.0.0';

/// Deneme derlemesinin numarası ve kod sürümü (ör. "5 · 037b577"); `android-apk.yml` verir. Mağaza sürümünde boştur.
const kBuildLabel = String.fromEnvironment('BUILD_LABEL');

/// Ekranda ve lisans sayfasında gösterilen sürüm.
const kVersionText = kBuildLabel == '' ? kAppVersion : '$kAppVersion ($kBuildLabel)';

/// Gizlilik metninde gösterilecek destek adresi. Boşsa metin mağaza sayfasındaki geliştirici
/// iletişim bilgisine yönlendirir. Yayınlayan kişi doldurur (docs/RELEASE.md); değişince
/// `dart run tool/make_privacy.dart` yeniden çalıştırılır.
const kSupportContact = '';

/// Gizlilik metninin son değiştiği gün. Metin değişince güncellenir.
const kPolicyDate = '2026-12-31';

/// Gizlilik metninin bölümleri, görünme sırasıyla: (başlık, gövde) ARB anahtarları.
const kPolicyKeys = [
  ('policySummaryTitle', 'policySummaryBody'),
  ('policyPhotosTitle', 'policyPhotosBody'),
  ('policyStorageTitle', 'policyStorageBody'),
  ('policySharingTitle', 'policySharingBody'),
  ('policyPurchaseTitle', 'policyPurchaseBody'),
  ('policyWebTitle', 'policyWebBody'),
  ('policyRightsTitle', 'policyRightsBody'),
  ('policyContactTitle', kSupportContact == '' ? 'policyContactStore' : 'policyContactMail'),
];
