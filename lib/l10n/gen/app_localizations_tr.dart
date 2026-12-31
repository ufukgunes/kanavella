// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Kanavella';

  @override
  String get tagline => 'Anılarını ilmek ilmek işle.';

  @override
  String get cancel => 'Vazgeç';

  @override
  String get ok => 'Tamam';

  @override
  String get save => 'Kaydet';

  @override
  String get delete => 'Sil';

  @override
  String get close => 'Kapat';

  @override
  String get next => 'İleri';

  @override
  String get undo => 'Geri al';

  @override
  String get redo => 'Yinele';

  @override
  String get retry => 'Tekrar dene';

  @override
  String get apply => 'Uygula';

  @override
  String get rename => 'Yeniden adlandır';

  @override
  String get share => 'Paylaş';

  @override
  String get saveToDevice => 'Cihaza kaydet';

  @override
  String errorGeneric(Object detail) {
    return 'Bir sorun oluştu: $detail';
  }

  @override
  String get cancelled => 'İptal edildi';

  @override
  String get testLabel => 'TEST';

  @override
  String get homeContinue => 'İşlemeye devam et';

  @override
  String get homeNewFromPhoto => 'Fotoğraf seç';

  @override
  String get homeNewText => 'İsim veya tarih';

  @override
  String get homeTrySample => 'Örnek dene';

  @override
  String get homeSampleFree => 'Papağan · 60 × 40 · ücretsiz';

  @override
  String get homeSamplePro => 'Papağan · 84 × 56 · Pro demo';

  @override
  String get homeSampleNote => 'Örnekler aktif proje hakkını kullanmaz.';

  @override
  String get homeProjects => 'Projeler';

  @override
  String get homeArchive => 'Tamamlanan ve arşivlenen';

  @override
  String get homeEmpty =>
      'Henüz proje yok. Bir fotoğraf, isim veya örnekle başla.';

  @override
  String lastBackup(Object date) {
    return 'Son yedek: $date';
  }

  @override
  String get neverBackedUp => 'Henüz yedeklenmedi';

  @override
  String progressPercent(Object percent) {
    return '%$percent tamamlandı';
  }

  @override
  String percentValue(Object value) {
    return '%$value';
  }

  @override
  String get noStitchesToDo => 'İşlenecek ilmek yok';

  @override
  String stitchesLabel(Object count) {
    return 'İlmek: $count';
  }

  @override
  String colorsLabel(Object count) {
    return 'Renk: $count';
  }

  @override
  String sizeLabel(Object w, Object h) {
    return '$w × $h ilmek';
  }

  @override
  String get sampleBadge => 'Örnek';

  @override
  String get archivedBadge => 'Arşivde';

  @override
  String get completedBadge => 'Tamamlandı';

  @override
  String get menuInventory => 'İpliklerim';

  @override
  String get menuSettings => 'Ayarlar';

  @override
  String get menuRestoreBackup => 'Yedekten geri yükle';

  @override
  String get webStorageWarning =>
      'Tarayıcı verileri her an silinebilir. Düzenli olarak yedek dışa aktar.';

  @override
  String get deviceOnlyNote =>
      'Her şey bu cihazda kalır. Cihaz içi kontrol noktası cihaz kaybına karşı korumaz: yedek dışa aktar.';

  @override
  String get cropTitle => 'Kırp';

  @override
  String get rotateLeft => 'Sola döndür';

  @override
  String get rotateRight => 'Sağa döndür';

  @override
  String get aspectFree => 'Özgün';

  @override
  String get transparentAreas => 'Saydam alanlar';

  @override
  String get transparentEmpty => 'Boş bırak';

  @override
  String get transparentFill => 'Renkle doldur';

  @override
  String get keepFullSource => 'Fotoğrafın tamamını sakla';

  @override
  String get keepFullSourceHint =>
      'Varsayılan kapalı. Kırpmayı sonradan değiştirmeni sağlar. Kopyada konum bilgisi yoktur ve bu cihazda kalır.';

  @override
  String get colorProfileAssumed =>
      'Bu fotoğrafın dönüştürülemeyen bir renk profili var; sRGB varsayıldı.';

  @override
  String imageTooLarge(Object size) {
    return 'Bu görsel çok büyük ($size). Daha küçük bir görsel seç.';
  }

  @override
  String get imageUnsupported =>
      'Desteklenmeyen görsel biçimi. JPEG, PNG veya WebP kullan.';

  @override
  String get imageCorrupt => 'Görsel okunamadı.';

  @override
  String get readingPhoto => 'Fotoğraf okunuyor…';

  @override
  String get cropHint =>
      'Kadrajlamak için sürükle ve yakınlaştır. Fotoğraf asla esnetilmez.';

  @override
  String get setupTitle => 'Kumaş ve boyut';

  @override
  String get fabricCount => 'Kumaş sıklığı';

  @override
  String get countCustom => 'Özel';

  @override
  String countValue(Object count) {
    return '$count count';
  }

  @override
  String get sizeByStitches => 'İlmek';

  @override
  String get sizeByPhysical => 'Bitmiş genişlik';

  @override
  String get widthStitches => 'Genişlik (ilmek)';

  @override
  String physicalWidth(Object unit) {
    return 'Genişlik ($unit)';
  }

  @override
  String get noExceed => 'Bu ölçüyü aşma';

  @override
  String actualSize(Object w, Object h, Object unit) {
    return 'Gerçekleşen: $w × $h $unit';
  }

  @override
  String margin(Object unit) {
    return 'Kenar payı, her kenar ($unit)';
  }

  @override
  String get patternSizeLabel => 'Desen ölçüsü';

  @override
  String get fabricCutLabel => 'Kesilecek kumaş';

  @override
  String get shoppingLabel => 'Alışveriş önerisi';

  @override
  String get maxColors => 'Renk sayısı';

  @override
  String get cleanup => 'Dağınık ilmek temizliği';

  @override
  String get cleanupDetailed => 'Detaylı';

  @override
  String get cleanupBalanced => 'Dengeli';

  @override
  String get cleanupEasy => 'Kolay';

  @override
  String get optionsTitle => 'Seçenekleri karşılaştır';

  @override
  String get modeDetailed => 'Detaylı';

  @override
  String get modeEconomic => 'Ekonomik';

  @override
  String get modeOwned => 'Elimdekilerle';

  @override
  String get modeDetailedHint => 'Tüm renkler içinden en yakın eşleşme';

  @override
  String modeEconomicHint(Object n) {
    return 'İpliklerinden başlar, en fazla $n yeni kod ekler';
  }

  @override
  String get modeOwnedHint => 'Yalnız elimde var dediğin iplikler';

  @override
  String newCodesLabel(Object count) {
    return 'Yeni kod: $count';
  }

  @override
  String isolatedLabel(Object count) {
    return 'İzole ilmek: $count';
  }

  @override
  String rowChangesLabel(Object count) {
    return 'Satırlarda renk geçişi: $count';
  }

  @override
  String deltaDetails(Object mean, Object p95) {
    return 'ΔE00 ortalama $mean · %95\'lik dilim $p95';
  }

  @override
  String uniqueColorsNote(Object count) {
    return 'Görselde yalnız $count farklı renk var.';
  }

  @override
  String get inventoryEmptyHint =>
      'İplik listen boş. İplik ekle veya örnek paleti kullan.';

  @override
  String get addThreads => 'İplik ekle';

  @override
  String get useSamplePalette => 'Örnek paleti kullan';

  @override
  String get generating => 'Desen hazırlanıyor…';

  @override
  String get stageSampling => 'Fotoğraf örnekleniyor';

  @override
  String get stageQuantizing => 'Renkler azaltılıyor';

  @override
  String get stageMatching => 'İplikler eşleştiriliyor';

  @override
  String get stageCleaning => 'Temizleniyor';

  @override
  String get useThisOption => 'Bu seçenekle devam et';

  @override
  String get proPreview => 'Pro önizleme';

  @override
  String get projectName => 'Proje adı';

  @override
  String get defaultProjectName => 'Desenim';

  @override
  String get economicNewLimit => 'İzin verilen yeni kod';

  @override
  String get details => 'Ayrıntılar';

  @override
  String timeEstimate(Object hours) {
    return 'Senin hızınla yaklaşık $hours saat';
  }

  @override
  String get paywallTitle => 'Kanavella Pro';

  @override
  String paywallReasonSize(Object max) {
    return 'Kenar başına $max ilmekten büyük desenler Pro gerektirir.';
  }

  @override
  String paywallReasonColors(Object max) {
    return '$max renkten fazlası Pro gerektirir.';
  }

  @override
  String get paywallReasonProjects =>
      'Ücretsiz sürüm bir aktif proje tutar. Tamamlanan projeler arşivde okunabilir kalır.';

  @override
  String paywallReasonInventory(Object max) {
    return 'Ücretsiz iplik listesi $max kayıt tutar.';
  }

  @override
  String get paywallReasonPalette =>
      'Ekonomik ve elimdekilerle paletleri kaydetmek Pro gerektirir.';

  @override
  String get paywallReasonCleanup =>
      'Kolay temizleme ve koruma maskesi Pro gerektirir.';

  @override
  String get paywallReasonPdf =>
      'Büyük baskı, renk vurgusu ve alışveriş CSV\'si Pro gerektirir.';

  @override
  String get benefitSize => '500 × 500 ilmeğe kadar';

  @override
  String get benefitColors => '120 renge kadar';

  @override
  String get benefitUnlimited => 'Proje ve iplikte sabit kota yok';

  @override
  String get benefitPalettes => 'Ekonomik ve elimdekilerle paletler';

  @override
  String get benefitCleanup => 'Koruma maskesi ve kolay temizleme';

  @override
  String get benefitPdf => 'Büyük baskı, renk vurgusu, alışveriş CSV\'si';

  @override
  String get paywallOneTime => 'Tek seferlik satın alma. Abonelik yok.';

  @override
  String buyPro(Object price) {
    return 'Pro satın al · $price';
  }

  @override
  String get restorePurchases => 'Satın alımları geri yükle';

  @override
  String get fitToFree => 'Ücretsiz sınıra indir ve devam et';

  @override
  String get notNow => 'Şimdi değil';

  @override
  String archiveAndContinue(Object name) {
    return '“$name” projesini arşivle ve devam et';
  }

  @override
  String get purchasePending =>
      'Ödeme bekleniyor. Çalışman olduğu gibi duruyor.';

  @override
  String get purchaseFailed =>
      'Satın alma başarısız. Çalışman olduğu gibi duruyor.';

  @override
  String get purchaseCancelled =>
      'Satın alma iptal edildi. Çalışman olduğu gibi duruyor.';

  @override
  String get purchaseSuccess => 'Pro açıldı. Teşekkürler!';

  @override
  String get purchaseRestoredNone => 'Geri yüklenecek satın alım bulunamadı.';

  @override
  String get purchaseUnavailable =>
      'Mağazaya şu anda ulaşılamıyor. Bağlantını kontrol edip tekrar dene.';

  @override
  String get paywallNoStore =>
      'Tarayıcıda satın alma yapılamıyor. Pro özelliklerini burada önizleyebilirsin. Mobil uygulamada yapılan satın alma yalnız o uygulamada geçerlidir.';

  @override
  String get purchaseNotConfigured =>
      'Mağaza ürünü henüz tanımlı değil. Bu derlemede satın alma yapılamaz.';

  @override
  String get purchaseRefunded =>
      'İade sonrası Pro kaldırıldı. Projelerin ve işaretlerin korunuyor.';

  @override
  String get testStoreLabel => 'TEST satın alma · gerçek ödeme yok';

  @override
  String get testOutcome => 'Test sonucu';

  @override
  String get tabPreview => 'Önizleme';

  @override
  String get tabEdit => 'Düzenle';

  @override
  String get tabStitch => 'İşle';

  @override
  String get tabMaterials => 'Malzemeler';

  @override
  String get tabShare => 'Paylaş';

  @override
  String get viewPhoto => 'Fotoğraf';

  @override
  String get viewColors => 'Renkler';

  @override
  String get viewSymbols => 'Sembol';

  @override
  String get viewFabric => 'İşlenmiş';

  @override
  String get viewHoop => 'Kasnak';

  @override
  String get fabricLight => 'Açık kumaş';

  @override
  String get fabricDark => 'Koyu kumaş';

  @override
  String get modeMove => 'Kaydır';

  @override
  String get modeMark => 'İşaretle';

  @override
  String get toolPaint => 'Boya';

  @override
  String get toolErase => 'Sil';

  @override
  String get toolPick => 'Renk al';

  @override
  String get toolProtect => 'Koru';

  @override
  String get toolUnprotect => 'Korumayı kaldır';

  @override
  String get replaceColor => 'Başka renkle birleştir';

  @override
  String get changeThread => 'İpliği değiştir';

  @override
  String get selectColor => 'Renk seç';

  @override
  String get beforeAfter => 'Önce / sonra';

  @override
  String changedStitches(Object count) {
    return 'Değişen ilmek: $count';
  }

  @override
  String get runCleanup => 'Dağınık ilmekleri temizle';

  @override
  String cleanupResult(Object count) {
    return 'Temizlenen ilmek: $count';
  }

  @override
  String get focusColor => 'Renge odaklan';

  @override
  String get allColors => 'Tüm renkler';

  @override
  String get markRow => 'Satır';

  @override
  String remainingLabel(Object count) {
    return 'Kalan: $count';
  }

  @override
  String lastPosition(Object x, Object y) {
    return 'Son konum: sütun $x, satır $y';
  }

  @override
  String get projectComplete => 'Desen tamamlandı!';

  @override
  String get revisionCreated =>
      'İlerlemen korunsun diye yeni bir revizyon oluşturuldu.';

  @override
  String get revisions => 'Revizyonlar';

  @override
  String get checkpoints => 'Kontrol noktaları';

  @override
  String get restoreThis => 'Geri dön';

  @override
  String get currentLabel => 'Geçerli';

  @override
  String revisionReason(Object reason, Object date) {
    return '$reason · $date';
  }

  @override
  String get reasonCreate => 'Oluşturuldu';

  @override
  String get reasonEdit => 'Düzenlendi';

  @override
  String get reasonRegenerate => 'Yeniden üretildi';

  @override
  String get reasonResize => 'Boyut değişti';

  @override
  String get reasonCleanup => 'Temizleme';

  @override
  String get reasonRestore => 'Geri dönüldü';

  @override
  String get reasonImport => 'İçe aktarıldı';

  @override
  String get reasonFirstChange => 'İlk değişiklik';

  @override
  String get archive => 'Arşivle';

  @override
  String get makeActive => 'Aktif yap';

  @override
  String get markCompleted => 'Tamamlandı olarak işaretle';

  @override
  String get deleteProject => 'Projeyi sil';

  @override
  String deleteConfirm(Object name) {
    return '“$name” ve tüm ilerlemesi silinsin mi? Bu işlem geri alınamaz.';
  }

  @override
  String get changeSizeOrColors => 'Boyutu veya renkleri değiştir';

  @override
  String get readOnlyHint =>
      'Pro özellikleri kilitli. Bu projeyi yine de görüntüleyebilir, işaretleyebilir ve yedekleyebilirsin.';

  @override
  String get archivedReadOnly =>
      'Bu proje arşivde. Görüntüleyebilir, PDF alabilir ve yedekleyebilirsin. Üzerinde çalışmak için aktif yap.';

  @override
  String get zoomIn => 'Yakınlaştır';

  @override
  String get zoomOut => 'Uzaklaştır';

  @override
  String get fitView => 'Sığdır';

  @override
  String get keyboardHint =>
      'Tuşlar: oklar imleci taşır, + ve − yakınlaştırır, Boşluk işaretler, Ctrl+Z geri alır, N sonraki öbek, F tam ekran, P ipliği bırakır';

  @override
  String get materialsTitle => 'Bu desenin iplikleri';

  @override
  String needLabel(Object m) {
    return 'Gereken $m m';
  }

  @override
  String get statusEnough => 'Yeterli';

  @override
  String statusShort(Object m) {
    return '$m m eksik';
  }

  @override
  String get statusUnknown => 'Miktar bilinmiyor';

  @override
  String get statusNotOwned => 'Elimde yok';

  @override
  String buySkeins(Object count) {
    return '$count adet al';
  }

  @override
  String get capacityUnknown => 'Çile ölçüsü bilinmiyor: yalnız ilmek sayısı';

  @override
  String get roughEstimate =>
      'Kaba tahmin. Daha iyi sonuç için iplik kullanımını kalibre et.';

  @override
  String get calibratedEstimate => 'Kendi kalibrasyonuna göre.';

  @override
  String get markOwned => 'Elimde var';

  @override
  String get markNotOwned => 'Elimde yok';

  @override
  String get setAmount => 'Miktar gir';

  @override
  String get demoNotice =>
      'DEMO renkler: bunlar satın alınabilir iplik kodları değildir.';

  @override
  String get screenColorNotice =>
      'Ekrandaki renkler gerçek iplikten farklı olabilir.';

  @override
  String get exportShoppingCsv => 'Alışveriş listesi (CSV)';

  @override
  String totalPrice(Object amount) {
    return 'Bilinen toplam: $amount';
  }

  @override
  String priceUnknownItems(Object count) {
    return 'Fiyatı bilinmeyen kalem: $count';
  }

  @override
  String get noShoppingNeeded =>
      'Bilinen miktarlara göre alınacak bir şey yok.';

  @override
  String get inventoryTitle => 'İpliklerim';

  @override
  String get addFromCatalog => 'Katalogdan ekle';

  @override
  String get importCsv => 'CSV içe aktar';

  @override
  String get undoImport => 'Toplu değişikliği geri al';

  @override
  String get searchHint => 'Kod veya ad ara';

  @override
  String get ownedLabel => 'Elimde var';

  @override
  String get amountLabel => 'Miktar (tek kat metre)';

  @override
  String get amountUnknown => 'Bilinmiyor';

  @override
  String get skeinLength => 'Çile uzunluğu (m)';

  @override
  String get skeinStrands => 'Çiledeki kat sayısı';

  @override
  String get separable => 'Katlar ayrılabilir';

  @override
  String get unitPrice => 'Birim fiyat';

  @override
  String get currency => 'Para birimi';

  @override
  String get csvPreviewTitle => 'İçe aktarım önizlemesi';

  @override
  String csvRowsOk(Object count) {
    return 'Hazır satır: $count';
  }

  @override
  String csvRowsBad(Object count) {
    return 'Sorunlu satır: $count';
  }

  @override
  String csvRowsUpdate(Object count) {
    return 'Listende zaten var, güncellenecek: $count';
  }

  @override
  String csvErrorLine(Object line, Object problem) {
    return 'Satır $line: $problem';
  }

  @override
  String get csvErrBrand => 'marka eksik';

  @override
  String get csvErrCode => 'kod eksik';

  @override
  String csvErrColor(Object value) {
    return 'geçersiz renk “$value”';
  }

  @override
  String get csvErrNumber => 'geçersiz sayı';

  @override
  String csvErrDuplicate(Object value) {
    return 'yinelenen kayıt “$value”';
  }

  @override
  String get csvErrColumns => 'sütun sayısı hatalı';

  @override
  String csvHeaderMissing(Object name) {
    return '“$name” sütunu eksik. Beklenen: brand, code, name, hex, lengthM, strands, unitPrice, currency';
  }

  @override
  String csvImported(Object count) {
    return 'İçe aktarılan iplik: $count';
  }

  @override
  String get calibration => 'İplik kullanımı';

  @override
  String get calPer100 => '100 çarpıda kullanılan uzunluk (m)';

  @override
  String get calStrands => 'İşlenen kat sayısı';

  @override
  String get calWaste => 'Kayıp payı (%)';

  @override
  String get calBackTravel => 'Arka geçiş oranı';

  @override
  String get calAllowance => 'Başlangıç ve bitiş payı (m)';

  @override
  String get calNotSet => 'Kalibre edilmedi';

  @override
  String get stitchesPerHour => 'Hızım (saatte ilmek)';

  @override
  String inventoryLimit(Object count, Object max) {
    return 'Ücretsiz liste: $count / $max';
  }

  @override
  String get pdfTitle => 'PDF şema';

  @override
  String get paperSize => 'Kâğıt';

  @override
  String get cellsPerPage => 'Sayfa başına ilmek';

  @override
  String get largePrint => 'Büyük baskı';

  @override
  String get colorCells => 'Renkli hücreler';

  @override
  String get highlightColor => 'Bir rengi vurgula';

  @override
  String pdfContents(int pages) {
    return 'İçerik: kapak, anahtar ve $pages şema sayfası. Fotoğraf, konum veya kişisel not yok.';
  }

  @override
  String get pdfPreview => 'Önizle ve paylaş';

  @override
  String get pdfPreparing => 'PDF hazırlanıyor…';

  @override
  String pdfMissingGlyph(Object symbol) {
    return 'PDF fontunda bir sembol eksik ($symbol). Dışa aktarım durduruldu.';
  }

  @override
  String get pdfDuplicate =>
      'Mükerrer sembol bulundu. Dışa aktarım durduruldu.';

  @override
  String get pdfEmpty => 'Dışa aktarılacak ilmek yok.';

  @override
  String get backupTitle => 'Proje yedeği';

  @override
  String get backupIncludePhoto => 'Fotoğrafı ekle';

  @override
  String threadOptions(Object thread) {
    return '$thread seçenekleri';
  }

  @override
  String backupContents(int revisions) {
    return 'İçerik: $revisions revizyon, desen, işaretler, palet kopyası ve ayarlar.';
  }

  @override
  String get backupPhotoIncluded => 'Fotoğraf dahil.';

  @override
  String get backupPhotoExcluded =>
      'Özgün fotoğraf dahil değil (yedekte desen boyutunda bir renk önizlemesi kalır). Daha sonra fotoğraftan yeniden üretmek için fotoğrafı tekrar seçmen gerekir.';

  @override
  String get backupExport => 'Yedeği dışa aktar';

  @override
  String get backupSaved => 'Yedek kaydedildi.';

  @override
  String backupImported(Object name) {
    return 'Yeni proje olarak içe aktarıldı: $name';
  }

  @override
  String get backupImportedArchived =>
      'Ücretsiz sürüm bir aktif proje tuttuğu için arşive aktarıldı.';

  @override
  String get backupErrTooLarge => 'Dosya çok büyük.';

  @override
  String get backupErrNotArchive => 'Bu bir Kanavella yedeği değil.';

  @override
  String get backupErrManifest => 'Yedekte geçerli bir manifest yok.';

  @override
  String get backupErrVersion =>
      'Bu yedek daha yeni bir sürümle oluşturulmuş ve açılamıyor.';

  @override
  String get backupErrPath => 'Yedek geçersiz bir dosya yolu içeriyor.';

  @override
  String get backupErrIntegrity => 'Yedek bozuk (bütünlük kontrolü başarısız).';

  @override
  String get backupErrGrid => 'Yedek geçersiz bir desen içeriyor.';

  @override
  String get backupErrData => 'Yedek geçersiz veri içeriyor.';

  @override
  String get backupUnchanged => 'Mevcut projelerin değiştirilmedi.';

  @override
  String get noEntitlementFromBackup => 'Yedekler satın alma hakkı taşımaz.';

  @override
  String get textTitle => 'İsim veya tarih';

  @override
  String get textLine1 => '1. satır';

  @override
  String get textLine2 => '2. satır (isteğe bağlı)';

  @override
  String get textSize => 'Harf boyu';

  @override
  String get textSizeSmall => 'Küçük';

  @override
  String get textSizeLarge => 'Büyük';

  @override
  String get textColor => 'Yazı rengi';

  @override
  String get background => 'Arka plan';

  @override
  String get backgroundEmpty => 'Boş bırak';

  @override
  String get frame => 'Çerçeve';

  @override
  String unsupportedChars(Object chars) {
    return 'Bu karakterler desteklenmiyor: $chars';
  }

  @override
  String get createPattern => 'Desen oluştur';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get language => 'Dil';

  @override
  String get systemLanguage => 'Cihaz dili';

  @override
  String get appearance => 'Görünüm';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeDark => 'Koyu';

  @override
  String get units => 'Ölçü birimi';

  @override
  String get unitCm => 'cm';

  @override
  String get unitInch => 'inç';

  @override
  String get proStatus => 'Pro';

  @override
  String get proActive => 'Pro etkin';

  @override
  String get freeVersion => 'Ücretsiz sürüm';

  @override
  String get privacy => 'Gizlilik';

  @override
  String get privacyText =>
      'Hesap yok, reklam yok, uzak fotoğraf işleme yok. Fotoğraflar, desenler ve notlar sen paylaşmadıkça cihazından çıkmaz. Analitik veya hata raporlarına asla gönderilmez.';

  @override
  String get catalogSources => 'İplik kataloğu kaynakları';

  @override
  String get licenses => 'Açık kaynak lisansları';

  @override
  String get errorStorage =>
      'Kaydedilemedi. Biraz yer açıp tekrar dene. Önceki verilerin değişmedi.';

  @override
  String get completeHint =>
      'Tüm ilmekler işaretlendi. Tamamlanan projelere taşınsın mı?';

  @override
  String get noSourcePhoto =>
      'Bu proje için saklanan fotoğraf yok. Devam etmek için fotoğrafı yeniden seç.';

  @override
  String get checkpointHint =>
      'Büyük değişikliklerden önce otomatik kaydedilir. Geri yükleme yeni bir revizyon oluşturur.';

  @override
  String demoCatalogSource(Object count, Object date) {
    return 'Kanavella için hazırlanmış $count özgün demo rengi ($date). Gerçek iplik kodu değildir ve satın alınamaz.';
  }

  @override
  String get fontSource =>
      'PDF yazı tipi: Noto Sans, SIL Open Font License 1.1. Piksel harfler: Kanavella\'nın özgün yazı tipi.';

  @override
  String get pdfKey => 'Renk anahtarı';

  @override
  String get pdfSymbol => 'Sembol';

  @override
  String get pdfBrand => 'Marka';

  @override
  String get pdfCode => 'Kod';

  @override
  String get pdfName => 'Ad';

  @override
  String get pdfStitches => 'İlmek';

  @override
  String get pdfColors => 'Renk';

  @override
  String get pdfStitchesUnit => 'ilmek';

  @override
  String pdfPageOf(Object page, Object total) {
    return 'Sayfa $page / $total';
  }

  @override
  String pdfChartPage(Object index, Object total) {
    return 'Şema $index / $total';
  }

  @override
  String pdfColumnsRows(Object c0, Object c1, Object r0, Object r1) {
    return 'Sütun $c0–$c1 · Satır $r0–$r1';
  }

  @override
  String get pdfPageMap => 'Şema sayfaları';

  @override
  String pdfPageShort(Object page) {
    return 's. $page';
  }

  @override
  String get pdfCreatedWith => 'Kanavella ile oluşturuldu';

  @override
  String pdfHighlightOf(Object color) {
    return 'Vurgulanan: $color';
  }

  @override
  String get pdfSaved => 'PDF kaydedildi.';

  @override
  String get pdfNoPreview =>
      'Önizleme burada kullanılamıyor. PDF\'yi yine de kaydedebilir veya paylaşabilirsin.';

  @override
  String get focusProtect => 'Odak bölgesini koru';

  @override
  String get focusHint =>
      'Çerçeveyi gözlerin, yüzün veya yazının üzerine sürükle, iki parmakla boyutlandır. Temizleme içindeki ilmekleri değiştirmez.';

  @override
  String get moveImage => 'Fotoğrafı taşı';

  @override
  String get moveFocus => 'Çerçeveyi taşı';

  @override
  String get focusActive => 'Odak bölgesi korunuyor';

  @override
  String get focusRemove => 'Odak bölgesini kaldır';

  @override
  String get resultOutdated =>
      'Ayarlar değişti. Görünen desenler önceki ayarlara ait.';

  @override
  String get updatePreview => 'Önizlemeyi güncelle';

  @override
  String shortCodesLabel(Object count) {
    return 'Miktarı yetmeyen: $count';
  }

  @override
  String unknownCodesLabel(Object count) {
    return 'Miktarı bilinmeyen: $count';
  }

  @override
  String get groupMissing => 'Eksik kodlar';

  @override
  String get groupShort => 'Yetersiz miktar';

  @override
  String get groupUnknown => 'Miktarı bilinmeyenler';

  @override
  String get groupEnough => 'Yeterli olanlar';

  @override
  String get shoppingUncertain =>
      'Bazı miktarlar bilinmiyor; ipliğin yeteceği kesin değil. Kontrol etmek için miktarları gir.';

  @override
  String get errorFileRead =>
      'Dosya okunamadı. Dosyanın hâlâ yerinde olduğunu ve erişime izin verildiğini kontrol et.';

  @override
  String backupOmitted(Object count) {
    return 'Boyut sınırı nedeniyle alınmayan en eski revizyon: $count';
  }

  @override
  String a11yCell(Object row, Object col) {
    return '$row. satır, $col. sütun';
  }

  @override
  String get a11yEmpty => 'boş';

  @override
  String get a11yDone => 'tamamlandı';

  @override
  String get a11yLeft => 'Sola git';

  @override
  String get a11yRight => 'Sağa git';

  @override
  String get a11yUp => 'Yukarı git';

  @override
  String get a11yDown => 'Aşağı git';

  @override
  String markRowN(Object n) {
    return '$n. satırı işaretle';
  }

  @override
  String unmarkRowN(Object n) {
    return '$n. satırın işaretini kaldır';
  }

  @override
  String get recrop => 'Kırpmayı değiştir';

  @override
  String get errorEngine =>
      'Desen hazırlanamadı. Daha küçük bir boyut veya daha az renk dene.';

  @override
  String get startupError =>
      'Kanavella verilerini açamadı. Cihazda boş yer olduğundan emin olup tekrar dene. Kayıtlı verilerin değişmedi.';

  @override
  String get saveFailedBanner =>
      'Son değişikliklerin henüz kaydedilemedi. Cihazda yer aç ve uygulamayı kapatma.';

  @override
  String get dataSetAside =>
      'Kayıtlı veri dosyası hasar görmüş ve okunamadı; Kanavella boş başladı. Hasarlı dosya cihazda saklandı. Projelerini yedekten geri yükleyebilirsin.';

  @override
  String get colorSource => 'Kullanılacak renkler';

  @override
  String get colorSourceDemo => 'Demo renkler';

  @override
  String colorSourceOwn(Object count) {
    return 'Benim listem ($count)';
  }

  @override
  String get colorSourceOwnHint =>
      'Yalnız kendi eklediğin ipliklerin renkleri kullanılır.';

  @override
  String get csvOwnHint =>
      'Kendi iplik markanı “Toplu ekle” ile kod ve renk yazarak ya da CSV dosyasıyla (brand, code, name, hex) ekle; desenler demo renkleri yerine bu renkleri kullanabilsin.';

  @override
  String get csvMarkOwned => 'Bu iplikler elimde var';

  @override
  String get csvMarkOwnedHint =>
      'Kapatırsan yalnız renk listesi olarak eklenir.';

  @override
  String get policyTitle => 'Gizlilik politikası';

  @override
  String policyDate(Object date) {
    return 'Son güncelleme: $date';
  }

  @override
  String get policySummaryTitle => 'Kısaca';

  @override
  String get policySummaryBody =>
      'Kanavella senin cihazında çalışır. Hesap, reklam, analitik ve izleme yoktur. Geliştirici fotoğraflarını, desenlerini veya başka bir kişisel verini almaz.';

  @override
  String get policyPhotosTitle => 'Fotoğraflar';

  @override
  String get policyPhotosBody =>
      'Her fotoğrafı sistemin seçicisiyle sen seçersin; uygulama galerinin kalanına erişemez. Fotoğraf cihazda işlenir. Projeyle birlikte yalnız küçük, kırpılmış ve konum bilgisi içermeyen bir kopya saklanır. Fotoğrafın tamamı ancak sen bu seçeneği açarsan tutulur.';

  @override
  String get policyStorageTitle => 'Cihazda ne saklanır';

  @override
  String get policyStorageBody =>
      'Projeler, ilmek işaretleri (günü ve sırasıyla), iplik listen, ayarlar ve Pro satın alımının durumu. Bir projeyi silmek verilerini de siler. Uygulamayı kaldırmak veya web sürümünde site verilerini temizlemek her şeyi siler.';

  @override
  String get policySharingTitle => 'Paylaşım ve yedekler';

  @override
  String get policySharingBody =>
      'Görseller, videolar, PDF\'ler ve yedek dosyaları yalnız sen kaydettiğinde veya paylaştığında uygulamadan çıkar ve yalnız gönderdiğin yere gider. PDF\'de fotoğraf, konum veya not yoktur. İlerleme videosunda yalnız desen ve, kapatmadıysan, tarih ile yüzde görünür. Android\'de uygulama verileri Google bulut yedeğine alınmaz. iPhone ve iPad\'de Apple ayarlarına göre kendi cihaz yedeğinin parçası olabilir.';

  @override
  String get policyPurchaseTitle => 'Satın almalar';

  @override
  String get policyPurchaseBody =>
      'Pro ve tasarım paketleri Google Play veya App Store üzerinden satın alınır. Ödemeyi mağaza kendi gizlilik politikasına göre işler. Uygulamaya yalnız ürün, işlem numarası ve durum bilgisi gelir ve cihazda saklanır. Kart bilgilerini hiçbir zaman görmez. Mobil uygulama ağ bağlantısını yalnız bunun için kullanır.';

  @override
  String get policyWebTitle => 'Web sürümü';

  @override
  String get policyWebBody =>
      'Fotoğraflar ve projeler tarayıcının deposunda kalır, yüklenmez. Her web sitesinde olduğu gibi, uygulamayı sunan sunucu IP adresi gibi olağan teknik erişim kayıtlarını tutabilir.';

  @override
  String get policyRightsTitle => 'Hakların ve çocuklar';

  @override
  String get policyRightsBody =>
      'Geliştirici sana ait kişisel veri tutmadığı için denetim tümüyle sendedir: verilerini uygulamada dışa aktarabilir, değiştirebilir veya silebilirsin. Uygulama çocuklara yönelik değildir ve çocuklar dahil hiç kimseden veri toplamaz.';

  @override
  String get policyContactTitle => 'Sorular ve değişiklikler';

  @override
  String get policyContactStore =>
      'Soruların için uygulamanın mağaza sayfasındaki geliştirici iletişim bilgisini kullan. Bu politika değişirse yeni sürümü yeni tarihiyle burada görünür.';

  @override
  String policyContactMail(Object contact) {
    return 'Sorular: $contact. Bu politika değişirse yeni sürümü yeni tarihiyle burada görünür.';
  }

  @override
  String get noneOwnedHint =>
      'Listendeki ipliklerin hiçbiri “elimde var” olarak işaretli değil. Elindekileri işaretle.';

  @override
  String get sampleProjectName => 'Papağan';

  @override
  String get modeArea => 'Alan';

  @override
  String get nextCluster => 'Sonraki öbek';

  @override
  String get fullScreen => 'Tam ekran';

  @override
  String get exitFullScreen => 'Tam ekrandan çık';

  @override
  String workedToday(Object today, Object week) {
    return 'Bugün: $today · Son 7 gün: $week';
  }

  @override
  String get timerStart => 'Süre tut';

  @override
  String timerStop(Object time) {
    return 'Durdur · $time';
  }

  @override
  String get timerHint => 'Süre tutarsan kalan süre kendi hızınla hesaplanır.';

  @override
  String measuredPace(Object count) {
    return 'Ölçülen hızın: saatte $count ilmek';
  }

  @override
  String get keepScreenOn => 'İşlerken ekranı açık tut';

  @override
  String get keepScreenOnHint =>
      'Yalnız İşle sekmesinde; 15 dakika dokunulmazsa ekran normale döner.';

  @override
  String get clearColor => 'Bu rengi boş bırak';

  @override
  String clearColorHint(Object count) {
    return '$count ilmek işlenmez, orada kumaş görünür. Geri alabilirsin.';
  }

  @override
  String get photoAdjust => 'Fotoğraf ayarı';

  @override
  String get adjustBrightness => 'Parlaklık';

  @override
  String get adjustContrast => 'Karşıtlık';

  @override
  String get adjustSaturation => 'Doygunluk';

  @override
  String get adjustHint =>
      'Yalnız desenin renklerini etkiler; fotoğrafın değişmez.';

  @override
  String get resetAdjust => 'Sıfırla';

  @override
  String get imageTitle => 'Görsel olarak paylaş';

  @override
  String get imageHint =>
      'Yalnız deseni gösterir; fotoğrafın ve proje adın görselde yer almaz.';

  @override
  String get imageProgress => 'İlerleme';

  @override
  String get imageSaved => 'Görsel kaydedildi.';

  @override
  String backupSuggest(Object count, Object name) {
    return '“$name” projesinde son yedekten bu yana $count ilmek işaretledin.';
  }

  @override
  String get backupNow => 'Yedekle';

  @override
  String get backupLater => 'Sonra';

  @override
  String get exportCsv => 'CSV olarak dışa aktar';

  @override
  String get listSaved => 'Liste kaydedildi.';

  @override
  String get csvOwnedInFile =>
      'Hangi ipliklerin elinde olduğu ve miktarları dosyadan alınır.';

  @override
  String get menuBackupAll => 'Tüm projeleri yedekle';

  @override
  String get backupScreenTitle => 'Yedekleme';

  @override
  String get backupAllTitle => 'Tüm projeler tek dosyada';

  @override
  String get backupAllIntro =>
      'Projelerin, işaretlerin ve iplik listen tek dosyaya kaydedilir. Telefon değiştirince dosyayı yeni telefonda geri yükle.';

  @override
  String backupAllContents(num projects, num threads) {
    return 'İçerik: $projects proje, $threads iplik.';
  }

  @override
  String get backupAllPhotos => 'Fotoğrafları ekle';

  @override
  String get backupAllPhotosOn => 'Fotoğraflar dahil; dosya daha büyük olur.';

  @override
  String get backupAllPhotosOff => 'Özgün fotoğraflar dahil değil.';

  @override
  String get backupAllRun => 'Hepsini yedekle';

  @override
  String backupAllPreparing(Object done, Object total) {
    return 'Hazırlanıyor: $done / $total';
  }

  @override
  String backupAllSaved(num projects, Object size) {
    return 'Yedek kaydedildi: $projects proje, $size.';
  }

  @override
  String backupAllFailed(Object names) {
    return 'Okunamadığı için yedeğe alınamayan: $names';
  }

  @override
  String backupAllPhotosOmitted(Object count) {
    return 'Boyut sınırı nedeniyle fotoğrafı alınmayan proje: $count';
  }

  @override
  String get backupAllTooLarge =>
      'Projelerin tek dosyaya sığmıyor. Büyük projeleri Paylaş sekmesinden ayrı ayrı yedekle.';

  @override
  String get backupAllEmpty => 'Yedeklenecek proje yok.';

  @override
  String backupSuggestMany(Object count) {
    return 'Son yedekten bu yana $count projede çok sayıda yeni ilmek işaretledin.';
  }

  @override
  String get restoreIntro =>
      'Tek projenin veya tüm projelerin yedek dosyasını seç. Cihazdaki projelerin değişmez.';

  @override
  String restoreSetDate(Object date) {
    return 'Yedek tarihi: $date';
  }

  @override
  String get restoreSetIntro =>
      'Seçtiklerin yeni proje olarak eklenir. Cihazdaki projelerin değişmez.';

  @override
  String get restoreSelectAll => 'Tümünü seç';

  @override
  String restoreOnDevice(Object progress) {
    return 'Bu cihazda zaten var ($progress).';
  }

  @override
  String get restoreDamaged => 'Dosyadaki kopyası bozuk, geri yüklenemez.';

  @override
  String get restoreThreads => 'İplik listesi';

  @override
  String restoreThreadsNew(Object count) {
    return 'Listende olmayan iplikler eklenir: $count. Var olanlar değişmez.';
  }

  @override
  String get restoreThreadsNone => 'Bu ipliklerin hepsi listende var.';

  @override
  String get restoreLimitProjects =>
      'Ücretsiz sürüm bir aktif proje tutar; fazlası arşive eklenir, hiçbiri kaybolmaz.';

  @override
  String restoreLimitThreads(Object count) {
    return 'Ücretsiz sürüm en çok $count iplik tutar; fazlası eklenmez.';
  }

  @override
  String get restoreProFirst => 'Pro aldıysan önce satın alımını geri yükle.';

  @override
  String get restoreRun => 'Seçilenleri geri yükle';

  @override
  String restoreRunning(Object done, Object total) {
    return 'Geri yükleniyor: $done / $total';
  }

  @override
  String restoreDone(Object count) {
    return 'Geri yüklenen proje: $count';
  }

  @override
  String restoreDoneArchived(Object count) {
    return 'Ücretsiz sınır nedeniyle arşive eklenen: $count';
  }

  @override
  String restoreDoneThreads(Object count) {
    return 'Eklenen iplik: $count';
  }

  @override
  String restoreThreadsSkipped(Object count) {
    return 'Ücretsiz sınır nedeniyle eklenmeyen iplik: $count';
  }

  @override
  String restoreFailed(Object names) {
    return 'Geri yüklenemeyen: $names';
  }

  @override
  String get parkThread => 'İpliği bırak';

  @override
  String get parkHint =>
      'Devam edeceğin ilmeğe dokun; iplik orada işaretlenir.';

  @override
  String get parkOnlyOpen => 'Henüz işlenmemiş bir ilmek seç.';

  @override
  String get parkOnlyFocus =>
      'Renk odağı açık: iplik yalnız odaktaki renge bırakılır.';

  @override
  String get parkedThreads => 'Bırakılan iplikler';

  @override
  String get parkedHint => 'İlmeği işaretleyince kendiliğinden kalkar.';

  @override
  String get parkRemove => 'İşareti kaldır';

  @override
  String get a11yParked => 'iplik burada bırakıldı';

  @override
  String showAllCount(Object count) {
    return 'Tümünü göster ($count)';
  }

  @override
  String get padAdd => 'Boşluk ekle';

  @override
  String get padHint =>
      'Fotoğrafın tamamı kalır, çerçevede artan yer boşluk olur. Sürükleyip küçülterek yerleştir.';

  @override
  String get paddedAreas => 'Eklenen boşluk';

  @override
  String maxHeight(Object unit) {
    return 'En fazla yükseklik ($unit)';
  }

  @override
  String get maxHeightHint => 'Boş bırakırsan yalnız genişlik sınırlanır.';

  @override
  String limitTooSmall(Object count) {
    return 'Desen bu ölçüye sığmıyor: en az $count ilmek genişlik gerekir.';
  }

  @override
  String get frameSize => 'Çerçeve ölçüsü';

  @override
  String get frameSizeHint =>
      'Çerçevenin görünen iç ölçüsünü yaz. Desen bu ölçüyü aşmaz.';

  @override
  String physicalHeight(Object unit) {
    return 'Yükseklik ($unit)';
  }

  @override
  String get swapSides => 'Yatay/dikey çevir';

  @override
  String sizeRange(Object min, Object max, Object unit) {
    return '$min–$max $unit arasında bir değer yaz.';
  }

  @override
  String get filmTitle => 'İlerleme videosu';

  @override
  String get filmHint =>
      'İlmekler işlediğin sırayla belirir. Videoda yalnız desen görünür; fotoğrafın ve proje adın yer almaz.';

  @override
  String get filmEmpty =>
      'İlmekleri işaretledikçe sıraları kaydedilir ve video burada oluşur.';

  @override
  String get filmWatch => 'Videoyu izle';

  @override
  String get filmPlay => 'Oynat';

  @override
  String get filmPause => 'Duraklat';

  @override
  String get filmReplay => 'Baştan oynat';

  @override
  String get filmPosition => 'Videodaki yer';

  @override
  String get filmSquare => 'Kare';

  @override
  String get filmTall => 'Dikey';

  @override
  String filmSeconds(Object count) {
    return '$count sn';
  }

  @override
  String filmSample(Object count) {
    return 'Örnek · $count sn';
  }

  @override
  String get filmCaption => 'Tarihi ve yüzdeyi göster';

  @override
  String filmPercent(Object percent) {
    return '%$percent';
  }

  @override
  String filmEarlier(Object count) {
    return 'Sırası bilinmeyen ilmekler videonun başında hazır görünür: $count.';
  }

  @override
  String filmFreeNote(Object count) {
    return 'Her uzunluğu burada izleyebilirsin. Ücretsiz sürüm $count saniyelik örneği kaydeder; daha uzun ve yüksek çözünürlüklü video Pro gerektirir.';
  }

  @override
  String get filmPreparing => 'Video hazırlanıyor… Uygulamayı açık tut.';

  @override
  String get filmSaved => 'Video kaydedildi.';

  @override
  String get filmFailed =>
      'Video hazırlanamadı. Uygulamayı açık tutup yeniden dene.';

  @override
  String get filmUnsupported =>
      'Bu tarayıcı video dosyası hazırlayamıyor. Videoyu burada izleyebilirsin.';

  @override
  String get paywallReasonVideo =>
      'Uzun ve yüksek çözünürlüklü ilerleme videosu Pro gerektirir.';

  @override
  String get benefitVideo => '60 saniyeye kadar ilerleme videosu';

  @override
  String get framedTitle => 'Çerçevede gör';

  @override
  String get framedHint =>
      'Desen bitmiş hâliyle ve gerçek ölçülerine göre çizilir. Görselde fotoğrafın ve proje adın yer almaz.';

  @override
  String get framedView => 'Görünüm';

  @override
  String get framedClose => 'Yakından';

  @override
  String get framedWall => 'Odada';

  @override
  String framedMugScale(String size) {
    return 'Yanındaki kupa $size yüksekliğinde.';
  }

  @override
  String framedSofaScale(String size) {
    return 'Altındaki kanepe $size genişliğinde.';
  }

  @override
  String get framedAuto => 'Desene göre';

  @override
  String framedInner(String size) {
    return 'İç ölçü: $size';
  }

  @override
  String framedOuter(String size) {
    return 'Dış ölçü: $size';
  }

  @override
  String get framedMat => 'Karton (paspartu)';

  @override
  String get framedNoMat => 'Bu ölçüde kartona yer kalmıyor.';

  @override
  String get framedLightWood => 'Açık ahşap';

  @override
  String get framedDarkWood => 'Koyu ahşap';

  @override
  String get framedBlack => 'Siyah';

  @override
  String get framedWhite => 'Beyaz';

  @override
  String get framedWallColor => 'Duvar';

  @override
  String get framedWallLight => 'Açık';

  @override
  String get framedWallGreen => 'Yeşil';

  @override
  String get framedWallDark => 'Koyu';

  @override
  String get framedFabric => 'Kumaş';

  @override
  String get bulkTitle => 'Toplu ekle';

  @override
  String get bulkHint =>
      'Elindeki ipliklerin rengine dokun ya da kodlarını yaz. Her işaret hemen kaydedilir.';

  @override
  String get bulkCodes => 'İplik kodları';

  @override
  String bulkExample(String example) {
    return 'Örnek: $example';
  }

  @override
  String get bulkMark => 'Kodları işaretle';

  @override
  String bulkMarked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count iplik işaretlendi',
      zero: 'Bu kodlar zaten işaretli',
    );
    return '$_temp0';
  }

  @override
  String bulkUnmarked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ipliğin işareti kaldırıldı',
    );
    return '$_temp0';
  }

  @override
  String bulkNotFound(String codes) {
    return 'Bu renk listesinde yok: $codes';
  }

  @override
  String get bulkOtherHint =>
      'Demo renkleri gerçek iplik kodu değildir. Kendi markanın kodlarını “Başka marka” ile rengiyle birlikte ekleyebilirsin.';

  @override
  String get bulkOtherBrand => 'Başka marka';

  @override
  String get bulkBrandName => 'Marka adı';

  @override
  String bulkPending(int count) {
    return 'Rengi seçilecek kodlar ($count)';
  }

  @override
  String get bulkPendingHint =>
      'Bir koda dokunup rengini seç; ancak o zaman listene eklenir.';

  @override
  String bulkPickColor(String code) {
    return '$code için renk seç';
  }

  @override
  String get bulkAll => 'Tümünü işaretle';

  @override
  String get bulkNone => 'İşaretleri kaldır';

  @override
  String bulkCount(int owned, int total) {
    return 'Elimde: $owned / $total';
  }

  @override
  String get colorHue => 'Renk tonu';

  @override
  String get colorLightness => 'Açıklık';

  @override
  String get colorHex => 'Renk kodu (#RRGGBB)';

  @override
  String get materialsAllOwned => 'Hepsi elimde';

  @override
  String get portraitTitle => 'Portre şablonu';

  @override
  String portraitActive(String shape) {
    return 'Şablon: $shape';
  }

  @override
  String get portraitHint =>
      'Fotoğrafın yalnız seçtiğin biçimin içinde kalan yeri işlenir. Altına ad ve tarih ekleyebilirsin.';

  @override
  String get portraitShape => 'Biçim';

  @override
  String get portraitFull => 'Dikdörtgen';

  @override
  String get portraitOval => 'Oval';

  @override
  String get portraitCircle => 'Daire';

  @override
  String get portraitHeart => 'Kalp';

  @override
  String get portraitArch => 'Kemer';

  @override
  String get portraitName => 'Ad (isteğe bağlı)';

  @override
  String get portraitDate => 'Tarih veya 2. satır (isteğe bağlı)';

  @override
  String get portraitMotif => 'Yazının yanındaki süs';

  @override
  String get portraitMotifNone => 'Süs yok';

  @override
  String get portraitPaw => 'Pati';

  @override
  String get portraitFlower => 'Çiçek';

  @override
  String get portraitStar => 'Yıldız';

  @override
  String get portraitOutline => 'Biçimin çevresine çizgi';

  @override
  String get portraitInk => 'Yazı, süs ve çizgi rengi';

  @override
  String get portraitInkHint =>
      'Bu renk izin verilen ipliklerde yoksa en yakını kullanılır.';

  @override
  String get portraitRemove => 'Şablonu kaldır';

  @override
  String get portraitEditText => 'Şablonun yazısını değiştir';

  @override
  String get portraitCropHint =>
      'Fotoğrafı biçimin içine yerleştir: sürükle ve yakınlaştır.';

  @override
  String get portraitOutside => 'Biçimin dışı';

  @override
  String portraitTextTooSmall(int width, int height) {
    return 'Yazı bu boyuta sığmıyor. Desen en az $width × $height ilmek olmalı; ya da yazıyı kısalt.';
  }

  @override
  String get portraitTextTooLong =>
      'Yazı bu kadrajda en büyük desene bile sığmıyor. Kısalt veya kadrajı genişlet.';

  @override
  String portraitResize(int width, int height) {
    return 'Boyutu $width × $height yap';
  }

  @override
  String get portraitMotifDropped =>
      'Süs bu boyutta yazının yanına sığmadığı için konmadı.';

  @override
  String get designsTitle => 'Hazır desenler';

  @override
  String get designsIntro =>
      'Kanavella için çizilmiş özgün desenler. Her pakette biri ücretsizdir; hepsine isim ve tarih ekleyebilirsin.';

  @override
  String packCount(Object count) {
    return 'Desen: $count';
  }

  @override
  String get packOwned => 'Açık';

  @override
  String get packUnlock => 'Paketi aç';

  @override
  String packBuy(Object price) {
    return 'Paketi satın al · $price';
  }

  @override
  String get designFree => 'Ücretsiz';

  @override
  String get designLocked => 'Kilitli';

  @override
  String get designText => 'İsim veya tarih ekle (isteğe bağlı)';

  @override
  String get designLine2 => '2. satır';

  @override
  String get designTextTooLong =>
      'Bu kelime desene göre çok uzun. Kısalt ya da boşlukla böl.';

  @override
  String designMerged(Object count) {
    return 'Renk listende yakın renk az olduğu için bazı tonlar aynı ipliğe düştü: $count';
  }

  @override
  String packBenefitDesigns(Object count) {
    return 'Özgün desen: $count, her biri en çok 60 × 60 ilmek';
  }

  @override
  String get packBenefitText => 'Desenin altına isim ve tarih ekle';

  @override
  String get packBenefitPro =>
      'Pro gerekmez. Paketler ve Pro ayrı satılır; biri diğerini açmaz.';

  @override
  String get packNoStore =>
      'Tarayıcıda satın alma yapılamıyor. Ücretsiz desenleri burada kullanabilir, diğerlerini önizleyebilirsin.';

  @override
  String get purchasePackSuccess => 'Paket açıldı. Teşekkürler!';

  @override
  String get purchasePackRefunded =>
      'İade sonrası paket kapandı. Oluşturduğun projeler duruyor.';

  @override
  String get purchaseRestoredSame => 'Satın alımların zaten açık.';
}
