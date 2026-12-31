// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Kanavella';

  @override
  String get tagline => 'Stitch your memories.';

  @override
  String get cancel => 'Cancel';

  @override
  String get ok => 'OK';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get close => 'Close';

  @override
  String get next => 'Next';

  @override
  String get undo => 'Undo';

  @override
  String get redo => 'Redo';

  @override
  String get retry => 'Try again';

  @override
  String get apply => 'Apply';

  @override
  String get rename => 'Rename';

  @override
  String get share => 'Share';

  @override
  String get saveToDevice => 'Save to device';

  @override
  String errorGeneric(Object detail) {
    return 'Something went wrong: $detail';
  }

  @override
  String get cancelled => 'Cancelled';

  @override
  String get testLabel => 'TEST';

  @override
  String get homeContinue => 'Continue stitching';

  @override
  String get homeNewFromPhoto => 'Choose a photo';

  @override
  String get homeNewText => 'Name or date';

  @override
  String get homeTrySample => 'Try a sample';

  @override
  String get homeSampleFree => 'Parrot · 60 × 40 · free';

  @override
  String get homeSamplePro => 'Parrot · 84 × 56 · Pro demo';

  @override
  String get homeSampleNote => 'Samples don\'t count as your active project.';

  @override
  String get homeProjects => 'Projects';

  @override
  String get homeArchive => 'Completed and archived';

  @override
  String get homeEmpty =>
      'No projects yet. Start with a photo, a name or a sample.';

  @override
  String lastBackup(Object date) {
    return 'Last backup: $date';
  }

  @override
  String get neverBackedUp => 'Not backed up yet';

  @override
  String progressPercent(Object percent) {
    return '$percent% done';
  }

  @override
  String percentValue(Object value) {
    return '$value%';
  }

  @override
  String get noStitchesToDo => 'No stitches to work';

  @override
  String stitchesLabel(Object count) {
    return 'Stitches: $count';
  }

  @override
  String colorsLabel(Object count) {
    return 'Colors: $count';
  }

  @override
  String sizeLabel(Object w, Object h) {
    return '$w × $h stitches';
  }

  @override
  String get sampleBadge => 'Sample';

  @override
  String get archivedBadge => 'Archived';

  @override
  String get completedBadge => 'Completed';

  @override
  String get menuInventory => 'My threads';

  @override
  String get menuSettings => 'Settings';

  @override
  String get menuRestoreBackup => 'Restore backup';

  @override
  String get webStorageWarning =>
      'Browser data can be cleared at any time. Export backups regularly.';

  @override
  String get deviceOnlyNote =>
      'Everything stays on this device. A checkpoint on the device does not protect against losing the device: export a backup.';

  @override
  String get cropTitle => 'Crop';

  @override
  String get rotateLeft => 'Rotate left';

  @override
  String get rotateRight => 'Rotate right';

  @override
  String get aspectFree => 'Original';

  @override
  String get transparentAreas => 'Transparent areas';

  @override
  String get transparentEmpty => 'Leave empty';

  @override
  String get transparentFill => 'Fill with color';

  @override
  String get keepFullSource => 'Keep the whole photo';

  @override
  String get keepFullSourceHint =>
      'Off by default. Lets you change the crop later. The copy has no location data and stays on this device.';

  @override
  String get colorProfileAssumed =>
      'This photo has a color profile that could not be converted; sRGB was assumed.';

  @override
  String imageTooLarge(Object size) {
    return 'This image is too large ($size). Choose a smaller one.';
  }

  @override
  String get imageUnsupported =>
      'Unsupported image format. Use JPEG, PNG or WebP.';

  @override
  String get imageCorrupt => 'The image could not be read.';

  @override
  String get readingPhoto => 'Reading photo…';

  @override
  String get cropHint =>
      'Drag and pinch to frame. The photo is never stretched.';

  @override
  String get setupTitle => 'Fabric and size';

  @override
  String get fabricCount => 'Fabric count';

  @override
  String get countCustom => 'Custom';

  @override
  String countValue(Object count) {
    return '$count ct';
  }

  @override
  String get sizeByStitches => 'Stitches';

  @override
  String get sizeByPhysical => 'Finished width';

  @override
  String get widthStitches => 'Width (stitches)';

  @override
  String physicalWidth(Object unit) {
    return 'Width ($unit)';
  }

  @override
  String get noExceed => 'Do not exceed this size';

  @override
  String actualSize(Object w, Object h, Object unit) {
    return 'Actual: $w × $h $unit';
  }

  @override
  String margin(Object unit) {
    return 'Margin per side ($unit)';
  }

  @override
  String get patternSizeLabel => 'Pattern size';

  @override
  String get fabricCutLabel => 'Fabric to cut';

  @override
  String get shoppingLabel => 'Suggested purchase';

  @override
  String get maxColors => 'Colors';

  @override
  String get cleanup => 'Stray stitch clean-up';

  @override
  String get cleanupDetailed => 'Detailed';

  @override
  String get cleanupBalanced => 'Balanced';

  @override
  String get cleanupEasy => 'Easy';

  @override
  String get optionsTitle => 'Compare options';

  @override
  String get modeDetailed => 'Detailed';

  @override
  String get modeEconomic => 'Economical';

  @override
  String get modeOwned => 'My threads';

  @override
  String get modeDetailedHint => 'Closest match from all available colors';

  @override
  String modeEconomicHint(Object n) {
    return 'Starts from your threads, adds up to $n new codes';
  }

  @override
  String get modeOwnedHint => 'Only threads you marked as owned';

  @override
  String newCodesLabel(Object count) {
    return 'New codes: $count';
  }

  @override
  String isolatedLabel(Object count) {
    return 'Isolated stitches: $count';
  }

  @override
  String rowChangesLabel(Object count) {
    return 'Color changes along rows: $count';
  }

  @override
  String deltaDetails(Object mean, Object p95) {
    return 'ΔE00 mean $mean · 95th percentile $p95';
  }

  @override
  String uniqueColorsNote(Object count) {
    return 'The image has only $count distinct colors.';
  }

  @override
  String get inventoryEmptyHint =>
      'Your thread list is empty. Add threads or use the sample palette.';

  @override
  String get addThreads => 'Add threads';

  @override
  String get useSamplePalette => 'Use sample palette';

  @override
  String get generating => 'Creating pattern…';

  @override
  String get stageSampling => 'Sampling the photo';

  @override
  String get stageQuantizing => 'Reducing colors';

  @override
  String get stageMatching => 'Matching threads';

  @override
  String get stageCleaning => 'Cleaning up';

  @override
  String get useThisOption => 'Use this option';

  @override
  String get proPreview => 'Pro preview';

  @override
  String get projectName => 'Project name';

  @override
  String get defaultProjectName => 'My pattern';

  @override
  String get economicNewLimit => 'New codes allowed';

  @override
  String get details => 'Details';

  @override
  String timeEstimate(Object hours) {
    return 'About $hours h at your pace';
  }

  @override
  String get paywallTitle => 'Kanavella Pro';

  @override
  String paywallReasonSize(Object max) {
    return 'Patterns larger than $max stitches per side need Pro.';
  }

  @override
  String paywallReasonColors(Object max) {
    return 'More than $max colors need Pro.';
  }

  @override
  String get paywallReasonProjects =>
      'The free version keeps one active project. Completed projects stay readable in the archive.';

  @override
  String paywallReasonInventory(Object max) {
    return 'The free thread list holds $max entries.';
  }

  @override
  String get paywallReasonPalette =>
      'Saving economical and my-threads palettes needs Pro.';

  @override
  String get paywallReasonCleanup =>
      'Easy clean-up and the protection mask need Pro.';

  @override
  String get paywallReasonPdf =>
      'Large print, color highlights and the shopping CSV need Pro.';

  @override
  String get benefitSize => 'Up to 500 × 500 stitches';

  @override
  String get benefitColors => 'Up to 120 colors';

  @override
  String get benefitUnlimited => 'No fixed limit on projects or threads';

  @override
  String get benefitPalettes => 'Economical and my-threads palettes';

  @override
  String get benefitCleanup => 'Protection mask and easy clean-up';

  @override
  String get benefitPdf => 'Large print, color highlights, shopping CSV';

  @override
  String get paywallOneTime => 'One-time purchase. No subscription.';

  @override
  String buyPro(Object price) {
    return 'Buy Pro · $price';
  }

  @override
  String get restorePurchases => 'Restore purchases';

  @override
  String get fitToFree => 'Reduce to free limits and continue';

  @override
  String get notNow => 'Not now';

  @override
  String archiveAndContinue(Object name) {
    return 'Archive “$name” and continue';
  }

  @override
  String get purchasePending => 'Payment pending. Your work is unchanged.';

  @override
  String get purchaseFailed => 'Purchase failed. Your work is unchanged.';

  @override
  String get purchaseCancelled => 'Purchase cancelled. Your work is unchanged.';

  @override
  String get purchaseSuccess => 'Pro unlocked. Thank you!';

  @override
  String get purchaseRestoredNone => 'No purchase found to restore.';

  @override
  String get purchaseUnavailable =>
      'Can\'t reach the store right now. Check your connection and try again.';

  @override
  String get paywallNoStore =>
      'Purchases aren\'t available in the browser. You can preview Pro features here. A purchase made in the mobile app applies to that app only.';

  @override
  String get purchaseNotConfigured =>
      'The store product is not set up yet. Purchases cannot be made in this build.';

  @override
  String get purchaseRefunded =>
      'Pro was removed after a refund. Your projects and marks are kept.';

  @override
  String get testStoreLabel => 'TEST purchase · no real payment';

  @override
  String get testOutcome => 'Test outcome';

  @override
  String get tabPreview => 'Preview';

  @override
  String get tabEdit => 'Edit';

  @override
  String get tabStitch => 'Stitch';

  @override
  String get tabMaterials => 'Materials';

  @override
  String get tabShare => 'Share';

  @override
  String get viewPhoto => 'Photo';

  @override
  String get viewColors => 'Colors';

  @override
  String get viewSymbols => 'Symbols';

  @override
  String get viewFabric => 'Stitched';

  @override
  String get viewHoop => 'Hoop';

  @override
  String get fabricLight => 'Light fabric';

  @override
  String get fabricDark => 'Dark fabric';

  @override
  String get modeMove => 'Move';

  @override
  String get modeMark => 'Mark';

  @override
  String get toolPaint => 'Paint';

  @override
  String get toolErase => 'Erase';

  @override
  String get toolPick => 'Pick';

  @override
  String get toolProtect => 'Protect';

  @override
  String get toolUnprotect => 'Unprotect';

  @override
  String get replaceColor => 'Merge into another color';

  @override
  String get changeThread => 'Change thread';

  @override
  String get selectColor => 'Select color';

  @override
  String get beforeAfter => 'Before / after';

  @override
  String changedStitches(Object count) {
    return 'Changed stitches: $count';
  }

  @override
  String get runCleanup => 'Clean up stray stitches';

  @override
  String cleanupResult(Object count) {
    return 'Cleaned stitches: $count';
  }

  @override
  String get focusColor => 'Focus color';

  @override
  String get allColors => 'All colors';

  @override
  String get markRow => 'Row';

  @override
  String remainingLabel(Object count) {
    return 'Remaining: $count';
  }

  @override
  String lastPosition(Object x, Object y) {
    return 'Last position: column $x, row $y';
  }

  @override
  String get projectComplete => 'Pattern complete!';

  @override
  String get revisionCreated =>
      'A new revision was created so your progress is kept.';

  @override
  String get revisions => 'Revisions';

  @override
  String get checkpoints => 'Checkpoints';

  @override
  String get restoreThis => 'Restore';

  @override
  String get currentLabel => 'Current';

  @override
  String revisionReason(Object reason, Object date) {
    return '$reason · $date';
  }

  @override
  String get reasonCreate => 'Created';

  @override
  String get reasonEdit => 'Edited';

  @override
  String get reasonRegenerate => 'Regenerated';

  @override
  String get reasonResize => 'Resized';

  @override
  String get reasonCleanup => 'Clean-up';

  @override
  String get reasonRestore => 'Restored';

  @override
  String get reasonImport => 'Imported';

  @override
  String get reasonFirstChange => 'First change';

  @override
  String get archive => 'Archive';

  @override
  String get makeActive => 'Make active';

  @override
  String get markCompleted => 'Mark completed';

  @override
  String get deleteProject => 'Delete project';

  @override
  String deleteConfirm(Object name) {
    return 'Delete “$name” and all of its progress? This cannot be undone.';
  }

  @override
  String get changeSizeOrColors => 'Change size or colors';

  @override
  String get readOnlyHint =>
      'Pro features are locked. You can still view, mark and back up this project.';

  @override
  String get archivedReadOnly =>
      'This project is in the archive. You can view it, export the PDF and back it up. Make it active to keep working on it.';

  @override
  String get zoomIn => 'Zoom in';

  @override
  String get zoomOut => 'Zoom out';

  @override
  String get fitView => 'Fit';

  @override
  String get keyboardHint =>
      'Keys: arrows move, + and − zoom, Space marks, Ctrl+Z undo, N next cluster, F full screen, P park thread';

  @override
  String get materialsTitle => 'Threads for this pattern';

  @override
  String needLabel(Object m) {
    return 'Need $m m';
  }

  @override
  String get statusEnough => 'Enough';

  @override
  String statusShort(Object m) {
    return 'Short by $m m';
  }

  @override
  String get statusUnknown => 'Amount unknown';

  @override
  String get statusNotOwned => 'Not owned';

  @override
  String buySkeins(Object count) {
    return 'Buy $count';
  }

  @override
  String get capacityUnknown => 'Skein size unknown: count only';

  @override
  String get roughEstimate =>
      'Rough estimate. Calibrate your thread use for a better figure.';

  @override
  String get calibratedEstimate => 'Based on your own calibration.';

  @override
  String get markOwned => 'I have it';

  @override
  String get markNotOwned => 'I don\'t have it';

  @override
  String get setAmount => 'Set amount';

  @override
  String get demoNotice =>
      'DEMO colors: these are not purchasable thread codes.';

  @override
  String get screenColorNotice =>
      'Colors on screen can differ from real thread.';

  @override
  String get exportShoppingCsv => 'Shopping list (CSV)';

  @override
  String totalPrice(Object amount) {
    return 'Known total: $amount';
  }

  @override
  String priceUnknownItems(Object count) {
    return 'Items without a price: $count';
  }

  @override
  String get noShoppingNeeded => 'Nothing to buy based on known amounts.';

  @override
  String get inventoryTitle => 'My threads';

  @override
  String get addFromCatalog => 'Add from catalog';

  @override
  String get importCsv => 'Import CSV';

  @override
  String get undoImport => 'Undo bulk change';

  @override
  String get searchHint => 'Search code or name';

  @override
  String get ownedLabel => 'Owned';

  @override
  String get amountLabel => 'Amount (single-strand meters)';

  @override
  String get amountUnknown => 'Unknown';

  @override
  String get skeinLength => 'Skein length (m)';

  @override
  String get skeinStrands => 'Strands per skein';

  @override
  String get separable => 'Strands can be separated';

  @override
  String get unitPrice => 'Unit price';

  @override
  String get currency => 'Currency';

  @override
  String get csvPreviewTitle => 'Import preview';

  @override
  String csvRowsOk(Object count) {
    return 'Rows ready: $count';
  }

  @override
  String csvRowsBad(Object count) {
    return 'Rows with problems: $count';
  }

  @override
  String csvRowsUpdate(Object count) {
    return 'Already in your list, will be updated: $count';
  }

  @override
  String csvErrorLine(Object line, Object problem) {
    return 'Line $line: $problem';
  }

  @override
  String get csvErrBrand => 'brand missing';

  @override
  String get csvErrCode => 'code missing';

  @override
  String csvErrColor(Object value) {
    return 'invalid color “$value”';
  }

  @override
  String get csvErrNumber => 'invalid number';

  @override
  String csvErrDuplicate(Object value) {
    return 'duplicate “$value”';
  }

  @override
  String get csvErrColumns => 'wrong column count';

  @override
  String csvHeaderMissing(Object name) {
    return 'Column “$name” is missing. Expected: brand, code, name, hex, lengthM, strands, unitPrice, currency';
  }

  @override
  String csvImported(Object count) {
    return 'Threads imported: $count';
  }

  @override
  String get calibration => 'Thread use';

  @override
  String get calPer100 => 'Length per 100 stitches (m)';

  @override
  String get calStrands => 'Strands used';

  @override
  String get calWaste => 'Waste (%)';

  @override
  String get calBackTravel => 'Back travel factor';

  @override
  String get calAllowance => 'Start and end allowance (m)';

  @override
  String get calNotSet => 'Not calibrated';

  @override
  String get stitchesPerHour => 'My pace (stitches per hour)';

  @override
  String inventoryLimit(Object count, Object max) {
    return 'Free list: $count of $max';
  }

  @override
  String get pdfTitle => 'PDF pattern';

  @override
  String get paperSize => 'Paper';

  @override
  String get cellsPerPage => 'Stitches per page';

  @override
  String get largePrint => 'Large print';

  @override
  String get colorCells => 'Colored cells';

  @override
  String get highlightColor => 'Highlight one color';

  @override
  String pdfContents(int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: '$pages chart pages',
      one: '1 chart page',
    );
    return 'Contains: cover, key and $_temp0. No photo, location or personal notes.';
  }

  @override
  String get pdfPreview => 'Preview and share';

  @override
  String get pdfPreparing => 'Preparing the PDF…';

  @override
  String pdfMissingGlyph(Object symbol) {
    return 'A symbol is missing from the PDF font ($symbol). Export stopped.';
  }

  @override
  String get pdfDuplicate => 'Duplicate symbols found. Export stopped.';

  @override
  String get pdfEmpty => 'There are no stitches to export.';

  @override
  String get backupTitle => 'Project backup';

  @override
  String get backupIncludePhoto => 'Include photo';

  @override
  String threadOptions(Object thread) {
    return 'Options for $thread';
  }

  @override
  String backupContents(int revisions) {
    String _temp0 = intl.Intl.pluralLogic(
      revisions,
      locale: localeName,
      other: '$revisions revisions',
      one: '1 revision',
    );
    return 'Contains: $_temp0, grid, marks, palette copy and settings.';
  }

  @override
  String get backupPhotoIncluded => 'The photo is included.';

  @override
  String get backupPhotoExcluded =>
      'The original photo is not included (the backup keeps a pattern-sized color preview). To regenerate from the photo later, choose it again.';

  @override
  String get backupExport => 'Export backup';

  @override
  String get backupSaved => 'Backup saved.';

  @override
  String backupImported(Object name) {
    return 'Imported as a new project: $name';
  }

  @override
  String get backupImportedArchived =>
      'Imported to the archive because the free version keeps one active project.';

  @override
  String get backupErrTooLarge => 'The file is too large.';

  @override
  String get backupErrNotArchive => 'This is not a Kanavella backup.';

  @override
  String get backupErrManifest => 'The backup has no valid manifest.';

  @override
  String get backupErrVersion =>
      'This backup was made by a newer version and cannot be opened.';

  @override
  String get backupErrPath => 'The backup contains an invalid file path.';

  @override
  String get backupErrIntegrity =>
      'The backup is damaged (integrity check failed).';

  @override
  String get backupErrGrid => 'The backup contains an invalid pattern.';

  @override
  String get backupErrData => 'The backup contains invalid data.';

  @override
  String get backupUnchanged => 'Your existing projects were not changed.';

  @override
  String get noEntitlementFromBackup => 'Backups never transfer purchases.';

  @override
  String get textTitle => 'Name or date';

  @override
  String get textLine1 => 'Line 1';

  @override
  String get textLine2 => 'Line 2 (optional)';

  @override
  String get textSize => 'Letter size';

  @override
  String get textSizeSmall => 'Small';

  @override
  String get textSizeLarge => 'Large';

  @override
  String get textColor => 'Text color';

  @override
  String get background => 'Background';

  @override
  String get backgroundEmpty => 'Leave empty';

  @override
  String get frame => 'Frame';

  @override
  String unsupportedChars(Object chars) {
    return 'These characters are not supported: $chars';
  }

  @override
  String get createPattern => 'Create pattern';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get systemLanguage => 'Device language';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get units => 'Units';

  @override
  String get unitCm => 'cm';

  @override
  String get unitInch => 'in';

  @override
  String get proStatus => 'Pro';

  @override
  String get proActive => 'Pro is active';

  @override
  String get freeVersion => 'Free version';

  @override
  String get privacy => 'Privacy';

  @override
  String get privacyText =>
      'No account, no ads and no remote photo processing. Photos, patterns and notes never leave your device unless you share them yourself. They are never sent to analytics or error reports.';

  @override
  String get catalogSources => 'Thread catalog sources';

  @override
  String get licenses => 'Open-source licenses';

  @override
  String get errorStorage =>
      'Could not save. Free some space and try again. Your previous data is unchanged.';

  @override
  String get completeHint =>
      'Every stitch is marked. Move it to completed projects?';

  @override
  String get noSourcePhoto =>
      'No photo is stored for this project. Choose the photo again to continue.';

  @override
  String get checkpointHint =>
      'Saved automatically before big changes. Restoring creates a new revision.';

  @override
  String demoCatalogSource(Object count, Object date) {
    return '$count original demo colors made for Kanavella ($date). They are not real thread codes and cannot be bought.';
  }

  @override
  String get fontSource =>
      'PDF font: Noto Sans, SIL Open Font License 1.1. Pixel letters: original Kanavella font.';

  @override
  String get pdfKey => 'Key';

  @override
  String get pdfSymbol => 'Symbol';

  @override
  String get pdfBrand => 'Brand';

  @override
  String get pdfCode => 'Code';

  @override
  String get pdfName => 'Name';

  @override
  String get pdfStitches => 'Stitches';

  @override
  String get pdfColors => 'Colors';

  @override
  String get pdfStitchesUnit => 'stitches';

  @override
  String pdfPageOf(Object page, Object total) {
    return 'Page $page of $total';
  }

  @override
  String pdfChartPage(Object index, Object total) {
    return 'Chart $index / $total';
  }

  @override
  String pdfColumnsRows(Object c0, Object c1, Object r0, Object r1) {
    return 'Columns $c0–$c1 · Rows $r0–$r1';
  }

  @override
  String get pdfPageMap => 'Chart pages';

  @override
  String pdfPageShort(Object page) {
    return 'p. $page';
  }

  @override
  String get pdfCreatedWith => 'Created with Kanavella';

  @override
  String pdfHighlightOf(Object color) {
    return 'Highlighted: $color';
  }

  @override
  String get pdfSaved => 'PDF saved.';

  @override
  String get pdfNoPreview =>
      'Preview is not available here. You can still save or share the PDF.';

  @override
  String get focusProtect => 'Protect focus area';

  @override
  String get focusHint =>
      'Drag the frame over eyes, a face or text and pinch to resize it. Clean-up never changes the stitches inside.';

  @override
  String get moveImage => 'Move photo';

  @override
  String get moveFocus => 'Move frame';

  @override
  String get focusActive => 'Focus area protected';

  @override
  String get focusRemove => 'Remove focus area';

  @override
  String get resultOutdated =>
      'The settings changed. The patterns shown belong to the previous settings.';

  @override
  String get updatePreview => 'Update preview';

  @override
  String shortCodesLabel(Object count) {
    return 'Not enough thread: $count';
  }

  @override
  String unknownCodesLabel(Object count) {
    return 'Amount unknown: $count';
  }

  @override
  String get groupMissing => 'Missing colors';

  @override
  String get groupShort => 'Not enough thread';

  @override
  String get groupUnknown => 'Amount unknown';

  @override
  String get groupEnough => 'Enough';

  @override
  String get shoppingUncertain =>
      'Some amounts are unknown, so it is not certain that you have enough. Enter amounts to check.';

  @override
  String get errorFileRead =>
      'The file could not be read. Check that it is still available and that access is allowed.';

  @override
  String backupOmitted(Object count) {
    return 'Oldest revisions left out because of the size limit: $count';
  }

  @override
  String a11yCell(Object row, Object col) {
    return 'Row $row, column $col';
  }

  @override
  String get a11yEmpty => 'empty';

  @override
  String get a11yDone => 'done';

  @override
  String get a11yLeft => 'Go left';

  @override
  String get a11yRight => 'Go right';

  @override
  String get a11yUp => 'Go up';

  @override
  String get a11yDown => 'Go down';

  @override
  String markRowN(Object n) {
    return 'Mark row $n';
  }

  @override
  String unmarkRowN(Object n) {
    return 'Unmark row $n';
  }

  @override
  String get recrop => 'Change crop';

  @override
  String get errorEngine =>
      'The pattern could not be created. Try a smaller size or fewer colors.';

  @override
  String get startupError =>
      'Kanavella could not open its data. Check that the device has free space and try again. Your saved data was not changed.';

  @override
  String get saveFailedBanner =>
      'Your latest changes are not saved yet. Free some space on the device and keep the app open.';

  @override
  String get dataSetAside =>
      'The saved data file was damaged and could not be read, so Kanavella started empty. The damaged file was kept on the device. You can restore your projects from a backup.';

  @override
  String get colorSource => 'Colors to use';

  @override
  String get colorSourceDemo => 'Demo colors';

  @override
  String colorSourceOwn(Object count) {
    return 'My list ($count)';
  }

  @override
  String get colorSourceOwnHint =>
      'Only the colors of threads you added yourself are used.';

  @override
  String get csvOwnHint =>
      'Add your own thread brand with “Add several” (codes and colors) or a CSV file (brand, code, name, hex). Patterns can then use those colors instead of the demo colors.';

  @override
  String get csvMarkOwned => 'I have these threads';

  @override
  String get csvMarkOwnedHint => 'Turn off to add them only as a color list.';

  @override
  String get policyTitle => 'Privacy policy';

  @override
  String policyDate(Object date) {
    return 'Last updated: $date';
  }

  @override
  String get policySummaryTitle => 'In short';

  @override
  String get policySummaryBody =>
      'Kanavella works on your device. There is no account, no advertising, no analytics and no tracking. The developer does not receive your photos, patterns or any other personal data.';

  @override
  String get policyPhotosTitle => 'Photos';

  @override
  String get policyPhotosBody =>
      'You choose each photo with the system picker; the app has no access to the rest of your gallery. The photo is converted on the device. Only a small cropped copy without location data is stored with the project. The whole photo is kept only if you turn that option on.';

  @override
  String get policyStorageTitle => 'What is stored on the device';

  @override
  String get policyStorageBody =>
      'Projects, stitch marks (with their day and order), your thread list, settings and the status of a Pro purchase. Deleting a project deletes its data. Removing the app, or clearing the site data in the web version, deletes everything.';

  @override
  String get policySharingTitle => 'Sharing and backups';

  @override
  String get policySharingBody =>
      'Images, videos, PDFs and backup files leave the app only when you save or share them, and go only where you send them. A PDF contains no photo, location or notes. A progress video shows only the pattern and, unless you turn them off, the date and percentage. On Android the app data is excluded from Google cloud backup. On iPhone and iPad it can be part of your own device backup, depending on your Apple settings.';

  @override
  String get policyPurchaseTitle => 'Purchases';

  @override
  String get policyPurchaseBody =>
      'Pro and design packs are bought through Google Play or the App Store. The store processes the payment under its own privacy policy. The app receives only the product, the transaction number and the status, and keeps them on the device. It never sees your card details. This is the only reason the mobile app uses a network connection.';

  @override
  String get policyWebTitle => 'Web version';

  @override
  String get policyWebBody =>
      'Photos and projects stay in your browser\'s storage and are not uploaded. Like any website, the server that delivers the app can keep ordinary technical access logs, such as the IP address.';

  @override
  String get policyRightsTitle => 'Your rights, and children';

  @override
  String get policyRightsBody =>
      'Because the developer holds no personal data about you, you control it entirely: you can export, change or delete it in the app. The app is not aimed at children and collects no data from anyone, children included.';

  @override
  String get policyContactTitle => 'Questions and changes';

  @override
  String get policyContactStore =>
      'For questions, use the developer contact shown on the app\'s store page. If this policy changes, the new version appears here with a new date.';

  @override
  String policyContactMail(Object contact) {
    return 'Questions: $contact. If this policy changes, the new version appears here with a new date.';
  }

  @override
  String get noneOwnedHint =>
      'None of the threads in your list is marked as owned. Mark the ones you have.';

  @override
  String get sampleProjectName => 'Parrot';

  @override
  String get modeArea => 'Area';

  @override
  String get nextCluster => 'Next cluster';

  @override
  String get fullScreen => 'Full screen';

  @override
  String get exitFullScreen => 'Exit full screen';

  @override
  String workedToday(Object today, Object week) {
    return 'Today: $today · Last 7 days: $week';
  }

  @override
  String get timerStart => 'Start timer';

  @override
  String timerStop(Object time) {
    return 'Stop · $time';
  }

  @override
  String get timerHint =>
      'Use the timer and the remaining time is worked out from your own pace.';

  @override
  String measuredPace(Object count) {
    return 'Your measured pace: $count stitches per hour';
  }

  @override
  String get keepScreenOn => 'Keep the screen on while stitching';

  @override
  String get keepScreenOnHint =>
      'Only on the Stitch tab. After 15 minutes without a touch the screen behaves as usual.';

  @override
  String get clearColor => 'Leave this color unstitched';

  @override
  String clearColorHint(Object count) {
    return '$count stitches are left out and the fabric shows there. You can undo this.';
  }

  @override
  String get photoAdjust => 'Photo adjustments';

  @override
  String get adjustBrightness => 'Brightness';

  @override
  String get adjustContrast => 'Contrast';

  @override
  String get adjustSaturation => 'Saturation';

  @override
  String get adjustHint =>
      'Only affects the pattern colors; your photo stays unchanged.';

  @override
  String get resetAdjust => 'Reset';

  @override
  String get imageTitle => 'Share as image';

  @override
  String get imageHint =>
      'Shows only the pattern; your photo and the project name are not in the image.';

  @override
  String get imageProgress => 'Progress';

  @override
  String get imageSaved => 'Image saved.';

  @override
  String backupSuggest(Object count, Object name) {
    return 'You have marked $count stitches in “$name” since the last backup.';
  }

  @override
  String get backupNow => 'Back up';

  @override
  String get backupLater => 'Later';

  @override
  String get exportCsv => 'Export CSV';

  @override
  String get listSaved => 'List saved.';

  @override
  String get csvOwnedInFile =>
      'Which threads you have and how much is taken from the file.';

  @override
  String get menuBackupAll => 'Back up all projects';

  @override
  String get backupScreenTitle => 'Backup';

  @override
  String get backupAllTitle => 'All projects in one file';

  @override
  String get backupAllIntro =>
      'Your projects, marks and thread list are saved in one file. When you change phones, restore the file on the new one.';

  @override
  String backupAllContents(num projects, num threads) {
    String _temp0 = intl.Intl.pluralLogic(
      projects,
      locale: localeName,
      other: '$projects projects',
      one: '1 project',
    );
    String _temp1 = intl.Intl.pluralLogic(
      threads,
      locale: localeName,
      other: '$threads threads',
      one: '1 thread',
    );
    return 'Contains: $_temp0, $_temp1.';
  }

  @override
  String get backupAllPhotos => 'Include photos';

  @override
  String get backupAllPhotosOn =>
      'The photos are included; the file gets larger.';

  @override
  String get backupAllPhotosOff => 'The original photos are not included.';

  @override
  String get backupAllRun => 'Back up all';

  @override
  String backupAllPreparing(Object done, Object total) {
    return 'Preparing: $done / $total';
  }

  @override
  String backupAllSaved(num projects, Object size) {
    String _temp0 = intl.Intl.pluralLogic(
      projects,
      locale: localeName,
      other: '$projects projects',
      one: '1 project',
    );
    return 'Backup saved: $_temp0, $size.';
  }

  @override
  String backupAllFailed(Object names) {
    return 'Could not be read and is not in the backup: $names';
  }

  @override
  String backupAllPhotosOmitted(Object count) {
    return 'Projects saved without their photo because of the size limit: $count';
  }

  @override
  String get backupAllTooLarge =>
      'Your projects do not fit in one file. Back up the large ones separately from their Share tab.';

  @override
  String get backupAllEmpty => 'There are no projects to back up.';

  @override
  String backupSuggestMany(Object count) {
    return 'You have marked many new stitches in $count projects since the last backup.';
  }

  @override
  String get restoreIntro =>
      'Choose the backup file of one project or of all projects. The projects on this device do not change.';

  @override
  String restoreSetDate(Object date) {
    return 'Backup date: $date';
  }

  @override
  String get restoreSetIntro =>
      'What you select is added as new projects. The projects on this device do not change.';

  @override
  String get restoreSelectAll => 'Select all';

  @override
  String restoreOnDevice(Object progress) {
    return 'Already on this device ($progress).';
  }

  @override
  String get restoreDamaged =>
      'Its copy in the file is damaged and cannot be restored.';

  @override
  String get restoreThreads => 'Thread list';

  @override
  String restoreThreadsNew(Object count) {
    return 'Threads missing from your list are added: $count. Existing ones do not change.';
  }

  @override
  String get restoreThreadsNone =>
      'All of these threads are already in your list.';

  @override
  String get restoreLimitProjects =>
      'The free version keeps one active project; the others are added to the archive and nothing is lost.';

  @override
  String restoreLimitThreads(Object count) {
    return 'The free version keeps up to $count threads; the rest are not added.';
  }

  @override
  String get restoreProFirst =>
      'If you bought Pro, restore your purchase first.';

  @override
  String get restoreRun => 'Restore selected';

  @override
  String restoreRunning(Object done, Object total) {
    return 'Restoring: $done / $total';
  }

  @override
  String restoreDone(Object count) {
    return 'Projects restored: $count';
  }

  @override
  String restoreDoneArchived(Object count) {
    return 'Added to the archive because of the free limit: $count';
  }

  @override
  String restoreDoneThreads(Object count) {
    return 'Threads added: $count';
  }

  @override
  String restoreThreadsSkipped(Object count) {
    return 'Threads not added because of the free limit: $count';
  }

  @override
  String restoreFailed(Object names) {
    return 'Could not be restored: $names';
  }

  @override
  String get parkThread => 'Park thread';

  @override
  String get parkHint =>
      'Tap the stitch where you will continue; the thread is marked there.';

  @override
  String get parkOnlyOpen => 'Choose a stitch that is not done yet.';

  @override
  String get parkOnlyFocus =>
      'Color focus is on: only the focused color can be parked.';

  @override
  String get parkedThreads => 'Parked threads';

  @override
  String get parkedHint => 'The marker disappears when you mark the stitch.';

  @override
  String get parkRemove => 'Remove marker';

  @override
  String get a11yParked => 'thread parked here';

  @override
  String showAllCount(Object count) {
    return 'Show all ($count)';
  }

  @override
  String get padAdd => 'Add space';

  @override
  String get padHint =>
      'The whole photo stays; the rest of the frame becomes empty space. Drag and pinch to place it.';

  @override
  String get paddedAreas => 'Added space';

  @override
  String maxHeight(Object unit) {
    return 'Maximum height ($unit)';
  }

  @override
  String get maxHeightHint => 'Leave empty to limit only the width.';

  @override
  String limitTooSmall(Object count) {
    return 'The pattern does not fit this size: it needs a width of at least $count stitches.';
  }

  @override
  String get frameSize => 'Frame size';

  @override
  String get frameSizeHint =>
      'Enter the visible inner size of the frame. The pattern will not exceed it.';

  @override
  String physicalHeight(Object unit) {
    return 'Height ($unit)';
  }

  @override
  String get swapSides => 'Swap width and height';

  @override
  String sizeRange(Object min, Object max, Object unit) {
    return 'Enter a value from $min to $max $unit.';
  }

  @override
  String get filmTitle => 'Progress video';

  @override
  String get filmHint =>
      'Your stitches appear in the order you made them. Only the pattern is shown; your photo and the project name are not in the video.';

  @override
  String get filmEmpty =>
      'As you mark stitches, their order is recorded and the video takes shape here.';

  @override
  String get filmWatch => 'Watch the video';

  @override
  String get filmPlay => 'Play';

  @override
  String get filmPause => 'Pause';

  @override
  String get filmReplay => 'Play again';

  @override
  String get filmPosition => 'Position in the video';

  @override
  String get filmSquare => 'Square';

  @override
  String get filmTall => 'Vertical';

  @override
  String filmSeconds(Object count) {
    return '$count sec';
  }

  @override
  String filmSample(Object count) {
    return 'Sample · $count sec';
  }

  @override
  String get filmCaption => 'Show date and percentage';

  @override
  String filmPercent(Object percent) {
    return '$percent%';
  }

  @override
  String filmEarlier(Object count) {
    return 'Stitches whose order is not known are there from the start of the video: $count.';
  }

  @override
  String filmFreeNote(Object count) {
    return 'You can watch every length here. The free version saves the $count-second sample; longer videos in high resolution need Pro.';
  }

  @override
  String get filmPreparing => 'Preparing the video… Keep the app open.';

  @override
  String get filmSaved => 'Video saved.';

  @override
  String get filmFailed =>
      'The video could not be prepared. Keep the app open and try again.';

  @override
  String get filmUnsupported =>
      'This browser cannot create a video file. You can watch the video here.';

  @override
  String get paywallReasonVideo =>
      'Longer progress videos in high resolution need Pro.';

  @override
  String get benefitVideo => 'Progress video up to 60 seconds';

  @override
  String get framedTitle => 'See it framed';

  @override
  String get framedHint =>
      'The pattern is shown finished and drawn to scale. Your photo and the project name are not in the picture.';

  @override
  String get framedView => 'View';

  @override
  String get framedClose => 'Close up';

  @override
  String get framedWall => 'In a room';

  @override
  String framedMugScale(String size) {
    return 'The mug beside it is $size tall.';
  }

  @override
  String framedSofaScale(String size) {
    return 'The sofa below it is $size wide.';
  }

  @override
  String get framedAuto => 'To fit the pattern';

  @override
  String framedInner(String size) {
    return 'Inner size: $size';
  }

  @override
  String framedOuter(String size) {
    return 'Outer size: $size';
  }

  @override
  String get framedMat => 'Mat board';

  @override
  String get framedNoMat => 'There is no room for a mat in this size.';

  @override
  String get framedLightWood => 'Light wood';

  @override
  String get framedDarkWood => 'Dark wood';

  @override
  String get framedBlack => 'Black';

  @override
  String get framedWhite => 'White';

  @override
  String get framedWallColor => 'Wall';

  @override
  String get framedWallLight => 'Light';

  @override
  String get framedWallGreen => 'Green';

  @override
  String get framedWallDark => 'Dark';

  @override
  String get framedFabric => 'Fabric';

  @override
  String get bulkTitle => 'Add several';

  @override
  String get bulkHint =>
      'Tap the colors you have or type their codes. Every mark is saved right away.';

  @override
  String get bulkCodes => 'Thread codes';

  @override
  String bulkExample(String example) {
    return 'Example: $example';
  }

  @override
  String get bulkMark => 'Mark codes';

  @override
  String bulkMarked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count threads marked',
      one: '1 thread marked',
      zero: 'These codes are already marked',
    );
    return '$_temp0';
  }

  @override
  String bulkUnmarked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count threads unmarked',
      one: '1 thread unmarked',
    );
    return '$_temp0';
  }

  @override
  String bulkNotFound(String codes) {
    return 'Not in this color list: $codes';
  }

  @override
  String get bulkOtherHint =>
      'Demo colors are not real thread codes. Use “Other brand” to add the codes of your own brand with their colors.';

  @override
  String get bulkOtherBrand => 'Other brand';

  @override
  String get bulkBrandName => 'Brand name';

  @override
  String bulkPending(int count) {
    return 'Codes that need a color ($count)';
  }

  @override
  String get bulkPendingHint =>
      'Tap a code and pick its color; only then is it added to your list.';

  @override
  String bulkPickColor(String code) {
    return 'Pick a color for $code';
  }

  @override
  String get bulkAll => 'Mark all';

  @override
  String get bulkNone => 'Clear marks';

  @override
  String bulkCount(int owned, int total) {
    return 'Owned: $owned of $total';
  }

  @override
  String get colorHue => 'Hue';

  @override
  String get colorLightness => 'Lightness';

  @override
  String get colorHex => 'Color code (#RRGGBB)';

  @override
  String get materialsAllOwned => 'I have all of these';

  @override
  String get portraitTitle => 'Portrait template';

  @override
  String portraitActive(String shape) {
    return 'Template: $shape';
  }

  @override
  String get portraitHint =>
      'Only the part of the photo inside the shape is stitched. You can add a name and a date below it.';

  @override
  String get portraitShape => 'Shape';

  @override
  String get portraitFull => 'Rectangle';

  @override
  String get portraitOval => 'Oval';

  @override
  String get portraitCircle => 'Circle';

  @override
  String get portraitHeart => 'Heart';

  @override
  String get portraitArch => 'Arch';

  @override
  String get portraitName => 'Name (optional)';

  @override
  String get portraitDate => 'Date or 2nd line (optional)';

  @override
  String get portraitMotif => 'Motif beside the text';

  @override
  String get portraitMotifNone => 'No motif';

  @override
  String get portraitPaw => 'Paw';

  @override
  String get portraitFlower => 'Flower';

  @override
  String get portraitStar => 'Star';

  @override
  String get portraitOutline => 'Line around the shape';

  @override
  String get portraitInk => 'Color of text, motif and line';

  @override
  String get portraitInkHint =>
      'If the allowed threads do not include this color, the closest one is used.';

  @override
  String get portraitRemove => 'Remove template';

  @override
  String get portraitEditText => 'Change the template text';

  @override
  String get portraitCropHint =>
      'Place the photo inside the shape: drag and zoom.';

  @override
  String get portraitOutside => 'Outside the shape';

  @override
  String portraitTextTooSmall(int width, int height) {
    return 'The text does not fit this size. The pattern needs at least $width × $height stitches, or shorten the text.';
  }

  @override
  String get portraitTextTooLong =>
      'The text does not fit even the largest pattern with this crop. Shorten it or choose a wider crop.';

  @override
  String portraitResize(int width, int height) {
    return 'Change size to $width × $height';
  }

  @override
  String get portraitMotifDropped =>
      'The motif was left out because it does not fit beside the text at this size.';

  @override
  String get designsTitle => 'Ready-made designs';

  @override
  String get designsIntro =>
      'Original designs drawn for Kanavella. One in each pack is free, and you can add a name and a date to any of them.';

  @override
  String packCount(Object count) {
    return 'Designs: $count';
  }

  @override
  String get packOwned => 'Unlocked';

  @override
  String get packUnlock => 'Unlock pack';

  @override
  String packBuy(Object price) {
    return 'Buy pack · $price';
  }

  @override
  String get designFree => 'Free';

  @override
  String get designLocked => 'Locked';

  @override
  String get designText => 'Add a name or date (optional)';

  @override
  String get designLine2 => 'Line 2';

  @override
  String get designTextTooLong =>
      'This word is too long for the design. Shorten it or split it with a space.';

  @override
  String designMerged(Object count) {
    return 'Your color list has few similar colors, so some shades became the same thread: $count';
  }

  @override
  String packBenefitDesigns(Object count) {
    return 'Original designs: $count, each up to 60 × 60 stitches';
  }

  @override
  String get packBenefitText => 'Add a name and a date below the design';

  @override
  String get packBenefitPro =>
      'Works without Pro. Packs and Pro are sold separately; neither includes the other.';

  @override
  String get packNoStore =>
      'Purchases aren\'t available in the browser. You can use the free designs here and preview the others.';

  @override
  String get purchasePackSuccess => 'Pack unlocked. Thank you!';

  @override
  String get purchasePackRefunded =>
      'The pack was locked after a refund. The projects you made are kept.';

  @override
  String get purchaseRestoredSame => 'Your purchases are already active.';
}
