import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('pt'),
    Locale('tr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Kanavella'**
  String get appTitle;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Stitch your memories.'**
  String get tagline;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @redo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get redo;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @saveToDevice.
  ///
  /// In en, this message translates to:
  /// **'Save to device'**
  String get saveToDevice;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong: {detail}'**
  String errorGeneric(Object detail);

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// No description provided for @testLabel.
  ///
  /// In en, this message translates to:
  /// **'TEST'**
  String get testLabel;

  /// No description provided for @homeContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue stitching'**
  String get homeContinue;

  /// No description provided for @homeNewFromPhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo'**
  String get homeNewFromPhoto;

  /// No description provided for @homeNewText.
  ///
  /// In en, this message translates to:
  /// **'Name or date'**
  String get homeNewText;

  /// No description provided for @homeTrySample.
  ///
  /// In en, this message translates to:
  /// **'Try a sample'**
  String get homeTrySample;

  /// No description provided for @homeSampleFree.
  ///
  /// In en, this message translates to:
  /// **'Parrot · 60 × 40 · free'**
  String get homeSampleFree;

  /// No description provided for @homeSamplePro.
  ///
  /// In en, this message translates to:
  /// **'Parrot · 84 × 56 · Pro demo'**
  String get homeSamplePro;

  /// No description provided for @homeSampleNote.
  ///
  /// In en, this message translates to:
  /// **'Samples don\'t count as your active project.'**
  String get homeSampleNote;

  /// No description provided for @homeProjects.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get homeProjects;

  /// No description provided for @homeArchive.
  ///
  /// In en, this message translates to:
  /// **'Completed and archived'**
  String get homeArchive;

  /// No description provided for @homeEmpty.
  ///
  /// In en, this message translates to:
  /// **'No projects yet. Start with a photo, a name or a sample.'**
  String get homeEmpty;

  /// No description provided for @lastBackup.
  ///
  /// In en, this message translates to:
  /// **'Last backup: {date}'**
  String lastBackup(Object date);

  /// No description provided for @neverBackedUp.
  ///
  /// In en, this message translates to:
  /// **'Not backed up yet'**
  String get neverBackedUp;

  /// No description provided for @progressPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% done'**
  String progressPercent(Object percent);

  /// No description provided for @percentValue.
  ///
  /// In en, this message translates to:
  /// **'{value}%'**
  String percentValue(Object value);

  /// No description provided for @noStitchesToDo.
  ///
  /// In en, this message translates to:
  /// **'No stitches to work'**
  String get noStitchesToDo;

  /// No description provided for @stitchesLabel.
  ///
  /// In en, this message translates to:
  /// **'Stitches: {count}'**
  String stitchesLabel(Object count);

  /// No description provided for @colorsLabel.
  ///
  /// In en, this message translates to:
  /// **'Colors: {count}'**
  String colorsLabel(Object count);

  /// No description provided for @sizeLabel.
  ///
  /// In en, this message translates to:
  /// **'{w} × {h} stitches'**
  String sizeLabel(Object w, Object h);

  /// No description provided for @sampleBadge.
  ///
  /// In en, this message translates to:
  /// **'Sample'**
  String get sampleBadge;

  /// No description provided for @archivedBadge.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get archivedBadge;

  /// No description provided for @completedBadge.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completedBadge;

  /// No description provided for @menuInventory.
  ///
  /// In en, this message translates to:
  /// **'My threads'**
  String get menuInventory;

  /// No description provided for @menuSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get menuSettings;

  /// No description provided for @menuRestoreBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore backup'**
  String get menuRestoreBackup;

  /// No description provided for @webStorageWarning.
  ///
  /// In en, this message translates to:
  /// **'Browser data can be cleared at any time. Export backups regularly.'**
  String get webStorageWarning;

  /// No description provided for @deviceOnlyNote.
  ///
  /// In en, this message translates to:
  /// **'Everything stays on this device. A checkpoint on the device does not protect against losing the device: export a backup.'**
  String get deviceOnlyNote;

  /// No description provided for @cropTitle.
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get cropTitle;

  /// No description provided for @rotateLeft.
  ///
  /// In en, this message translates to:
  /// **'Rotate left'**
  String get rotateLeft;

  /// No description provided for @rotateRight.
  ///
  /// In en, this message translates to:
  /// **'Rotate right'**
  String get rotateRight;

  /// No description provided for @aspectFree.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get aspectFree;

  /// No description provided for @transparentAreas.
  ///
  /// In en, this message translates to:
  /// **'Transparent areas'**
  String get transparentAreas;

  /// No description provided for @transparentEmpty.
  ///
  /// In en, this message translates to:
  /// **'Leave empty'**
  String get transparentEmpty;

  /// No description provided for @transparentFill.
  ///
  /// In en, this message translates to:
  /// **'Fill with color'**
  String get transparentFill;

  /// No description provided for @keepFullSource.
  ///
  /// In en, this message translates to:
  /// **'Keep the whole photo'**
  String get keepFullSource;

  /// No description provided for @keepFullSourceHint.
  ///
  /// In en, this message translates to:
  /// **'Off by default. Lets you change the crop later. The copy has no location data and stays on this device.'**
  String get keepFullSourceHint;

  /// No description provided for @colorProfileAssumed.
  ///
  /// In en, this message translates to:
  /// **'This photo has a color profile that could not be converted; sRGB was assumed.'**
  String get colorProfileAssumed;

  /// No description provided for @imageTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This image is too large ({size}). Choose a smaller one.'**
  String imageTooLarge(Object size);

  /// No description provided for @imageUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Unsupported image format. Use JPEG, PNG or WebP.'**
  String get imageUnsupported;

  /// No description provided for @imageCorrupt.
  ///
  /// In en, this message translates to:
  /// **'The image could not be read.'**
  String get imageCorrupt;

  /// No description provided for @readingPhoto.
  ///
  /// In en, this message translates to:
  /// **'Reading photo…'**
  String get readingPhoto;

  /// No description provided for @cropHint.
  ///
  /// In en, this message translates to:
  /// **'Drag and pinch to frame. The photo is never stretched.'**
  String get cropHint;

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'Fabric and size'**
  String get setupTitle;

  /// No description provided for @fabricCount.
  ///
  /// In en, this message translates to:
  /// **'Fabric count'**
  String get fabricCount;

  /// No description provided for @countCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get countCustom;

  /// No description provided for @countValue.
  ///
  /// In en, this message translates to:
  /// **'{count} ct'**
  String countValue(Object count);

  /// No description provided for @sizeByStitches.
  ///
  /// In en, this message translates to:
  /// **'Stitches'**
  String get sizeByStitches;

  /// No description provided for @sizeByPhysical.
  ///
  /// In en, this message translates to:
  /// **'Finished width'**
  String get sizeByPhysical;

  /// No description provided for @widthStitches.
  ///
  /// In en, this message translates to:
  /// **'Width (stitches)'**
  String get widthStitches;

  /// No description provided for @physicalWidth.
  ///
  /// In en, this message translates to:
  /// **'Width ({unit})'**
  String physicalWidth(Object unit);

  /// No description provided for @noExceed.
  ///
  /// In en, this message translates to:
  /// **'Do not exceed this size'**
  String get noExceed;

  /// No description provided for @actualSize.
  ///
  /// In en, this message translates to:
  /// **'Actual: {w} × {h} {unit}'**
  String actualSize(Object w, Object h, Object unit);

  /// No description provided for @margin.
  ///
  /// In en, this message translates to:
  /// **'Margin per side ({unit})'**
  String margin(Object unit);

  /// No description provided for @patternSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Pattern size'**
  String get patternSizeLabel;

  /// No description provided for @fabricCutLabel.
  ///
  /// In en, this message translates to:
  /// **'Fabric to cut'**
  String get fabricCutLabel;

  /// No description provided for @shoppingLabel.
  ///
  /// In en, this message translates to:
  /// **'Suggested purchase'**
  String get shoppingLabel;

  /// No description provided for @maxColors.
  ///
  /// In en, this message translates to:
  /// **'Colors'**
  String get maxColors;

  /// No description provided for @cleanup.
  ///
  /// In en, this message translates to:
  /// **'Stray stitch clean-up'**
  String get cleanup;

  /// No description provided for @cleanupDetailed.
  ///
  /// In en, this message translates to:
  /// **'Detailed'**
  String get cleanupDetailed;

  /// No description provided for @cleanupBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get cleanupBalanced;

  /// No description provided for @cleanupEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get cleanupEasy;

  /// No description provided for @optionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Compare options'**
  String get optionsTitle;

  /// No description provided for @modeDetailed.
  ///
  /// In en, this message translates to:
  /// **'Detailed'**
  String get modeDetailed;

  /// No description provided for @modeEconomic.
  ///
  /// In en, this message translates to:
  /// **'Economical'**
  String get modeEconomic;

  /// No description provided for @modeOwned.
  ///
  /// In en, this message translates to:
  /// **'My threads'**
  String get modeOwned;

  /// No description provided for @modeDetailedHint.
  ///
  /// In en, this message translates to:
  /// **'Closest match from all available colors'**
  String get modeDetailedHint;

  /// No description provided for @modeEconomicHint.
  ///
  /// In en, this message translates to:
  /// **'Starts from your threads, adds up to {n} new codes'**
  String modeEconomicHint(Object n);

  /// No description provided for @modeOwnedHint.
  ///
  /// In en, this message translates to:
  /// **'Only threads you marked as owned'**
  String get modeOwnedHint;

  /// No description provided for @newCodesLabel.
  ///
  /// In en, this message translates to:
  /// **'New codes: {count}'**
  String newCodesLabel(Object count);

  /// No description provided for @isolatedLabel.
  ///
  /// In en, this message translates to:
  /// **'Isolated stitches: {count}'**
  String isolatedLabel(Object count);

  /// No description provided for @rowChangesLabel.
  ///
  /// In en, this message translates to:
  /// **'Color changes along rows: {count}'**
  String rowChangesLabel(Object count);

  /// No description provided for @deltaDetails.
  ///
  /// In en, this message translates to:
  /// **'ΔE00 mean {mean} · 95th percentile {p95}'**
  String deltaDetails(Object mean, Object p95);

  /// No description provided for @uniqueColorsNote.
  ///
  /// In en, this message translates to:
  /// **'The image has only {count} distinct colors.'**
  String uniqueColorsNote(Object count);

  /// No description provided for @inventoryEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Your thread list is empty. Add threads or use the sample palette.'**
  String get inventoryEmptyHint;

  /// No description provided for @addThreads.
  ///
  /// In en, this message translates to:
  /// **'Add threads'**
  String get addThreads;

  /// No description provided for @useSamplePalette.
  ///
  /// In en, this message translates to:
  /// **'Use sample palette'**
  String get useSamplePalette;

  /// No description provided for @generating.
  ///
  /// In en, this message translates to:
  /// **'Creating pattern…'**
  String get generating;

  /// No description provided for @stageSampling.
  ///
  /// In en, this message translates to:
  /// **'Sampling the photo'**
  String get stageSampling;

  /// No description provided for @stageQuantizing.
  ///
  /// In en, this message translates to:
  /// **'Reducing colors'**
  String get stageQuantizing;

  /// No description provided for @stageMatching.
  ///
  /// In en, this message translates to:
  /// **'Matching threads'**
  String get stageMatching;

  /// No description provided for @stageCleaning.
  ///
  /// In en, this message translates to:
  /// **'Cleaning up'**
  String get stageCleaning;

  /// No description provided for @useThisOption.
  ///
  /// In en, this message translates to:
  /// **'Use this option'**
  String get useThisOption;

  /// No description provided for @proPreview.
  ///
  /// In en, this message translates to:
  /// **'Pro preview'**
  String get proPreview;

  /// No description provided for @projectName.
  ///
  /// In en, this message translates to:
  /// **'Project name'**
  String get projectName;

  /// No description provided for @defaultProjectName.
  ///
  /// In en, this message translates to:
  /// **'My pattern'**
  String get defaultProjectName;

  /// No description provided for @economicNewLimit.
  ///
  /// In en, this message translates to:
  /// **'New codes allowed'**
  String get economicNewLimit;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @timeEstimate.
  ///
  /// In en, this message translates to:
  /// **'About {hours} h at your pace'**
  String timeEstimate(Object hours);

  /// No description provided for @paywallTitle.
  ///
  /// In en, this message translates to:
  /// **'Kanavella Pro'**
  String get paywallTitle;

  /// No description provided for @paywallReasonSize.
  ///
  /// In en, this message translates to:
  /// **'Patterns larger than {max} stitches per side need Pro.'**
  String paywallReasonSize(Object max);

  /// No description provided for @paywallReasonColors.
  ///
  /// In en, this message translates to:
  /// **'More than {max} colors need Pro.'**
  String paywallReasonColors(Object max);

  /// No description provided for @paywallReasonProjects.
  ///
  /// In en, this message translates to:
  /// **'The free version keeps one active project. Completed projects stay readable in the archive.'**
  String get paywallReasonProjects;

  /// No description provided for @paywallReasonInventory.
  ///
  /// In en, this message translates to:
  /// **'The free thread list holds {max} entries.'**
  String paywallReasonInventory(Object max);

  /// No description provided for @paywallReasonPalette.
  ///
  /// In en, this message translates to:
  /// **'Saving economical and my-threads palettes needs Pro.'**
  String get paywallReasonPalette;

  /// No description provided for @paywallReasonCleanup.
  ///
  /// In en, this message translates to:
  /// **'Easy clean-up and the protection mask need Pro.'**
  String get paywallReasonCleanup;

  /// No description provided for @paywallReasonPdf.
  ///
  /// In en, this message translates to:
  /// **'Large print, color highlights and the shopping CSV need Pro.'**
  String get paywallReasonPdf;

  /// No description provided for @benefitSize.
  ///
  /// In en, this message translates to:
  /// **'Up to 500 × 500 stitches'**
  String get benefitSize;

  /// No description provided for @benefitColors.
  ///
  /// In en, this message translates to:
  /// **'Up to 120 colors'**
  String get benefitColors;

  /// No description provided for @benefitUnlimited.
  ///
  /// In en, this message translates to:
  /// **'No fixed limit on projects or threads'**
  String get benefitUnlimited;

  /// No description provided for @benefitPalettes.
  ///
  /// In en, this message translates to:
  /// **'Economical and my-threads palettes'**
  String get benefitPalettes;

  /// No description provided for @benefitCleanup.
  ///
  /// In en, this message translates to:
  /// **'Protection mask and easy clean-up'**
  String get benefitCleanup;

  /// No description provided for @benefitPdf.
  ///
  /// In en, this message translates to:
  /// **'Large print, color highlights, shopping CSV'**
  String get benefitPdf;

  /// No description provided for @paywallOneTime.
  ///
  /// In en, this message translates to:
  /// **'One-time purchase. No subscription.'**
  String get paywallOneTime;

  /// No description provided for @buyPro.
  ///
  /// In en, this message translates to:
  /// **'Buy Pro · {price}'**
  String buyPro(Object price);

  /// No description provided for @restorePurchases.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get restorePurchases;

  /// No description provided for @fitToFree.
  ///
  /// In en, this message translates to:
  /// **'Reduce to free limits and continue'**
  String get fitToFree;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @archiveAndContinue.
  ///
  /// In en, this message translates to:
  /// **'Archive “{name}” and continue'**
  String archiveAndContinue(Object name);

  /// No description provided for @purchasePending.
  ///
  /// In en, this message translates to:
  /// **'Payment pending. Your work is unchanged.'**
  String get purchasePending;

  /// No description provided for @purchaseFailed.
  ///
  /// In en, this message translates to:
  /// **'Purchase failed. Your work is unchanged.'**
  String get purchaseFailed;

  /// No description provided for @purchaseCancelled.
  ///
  /// In en, this message translates to:
  /// **'Purchase cancelled. Your work is unchanged.'**
  String get purchaseCancelled;

  /// No description provided for @purchaseSuccess.
  ///
  /// In en, this message translates to:
  /// **'Pro unlocked. Thank you!'**
  String get purchaseSuccess;

  /// No description provided for @purchaseRestoredNone.
  ///
  /// In en, this message translates to:
  /// **'No purchase found to restore.'**
  String get purchaseRestoredNone;

  /// No description provided for @purchaseUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the store right now. Check your connection and try again.'**
  String get purchaseUnavailable;

  /// No description provided for @paywallNoStore.
  ///
  /// In en, this message translates to:
  /// **'Purchases aren\'t available in the browser. You can preview Pro features here. A purchase made in the mobile app applies to that app only.'**
  String get paywallNoStore;

  /// No description provided for @purchaseNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'The store product is not set up yet. Purchases cannot be made in this build.'**
  String get purchaseNotConfigured;

  /// No description provided for @purchaseRefunded.
  ///
  /// In en, this message translates to:
  /// **'Pro was removed after a refund. Your projects and marks are kept.'**
  String get purchaseRefunded;

  /// No description provided for @testStoreLabel.
  ///
  /// In en, this message translates to:
  /// **'TEST purchase · no real payment'**
  String get testStoreLabel;

  /// No description provided for @testOutcome.
  ///
  /// In en, this message translates to:
  /// **'Test outcome'**
  String get testOutcome;

  /// No description provided for @tabPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get tabPreview;

  /// No description provided for @tabEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get tabEdit;

  /// No description provided for @tabStitch.
  ///
  /// In en, this message translates to:
  /// **'Stitch'**
  String get tabStitch;

  /// No description provided for @tabMaterials.
  ///
  /// In en, this message translates to:
  /// **'Materials'**
  String get tabMaterials;

  /// No description provided for @tabShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get tabShare;

  /// No description provided for @viewPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get viewPhoto;

  /// No description provided for @viewColors.
  ///
  /// In en, this message translates to:
  /// **'Colors'**
  String get viewColors;

  /// No description provided for @viewSymbols.
  ///
  /// In en, this message translates to:
  /// **'Symbols'**
  String get viewSymbols;

  /// No description provided for @viewFabric.
  ///
  /// In en, this message translates to:
  /// **'Stitched'**
  String get viewFabric;

  /// No description provided for @viewHoop.
  ///
  /// In en, this message translates to:
  /// **'Hoop'**
  String get viewHoop;

  /// No description provided for @fabricLight.
  ///
  /// In en, this message translates to:
  /// **'Light fabric'**
  String get fabricLight;

  /// No description provided for @fabricDark.
  ///
  /// In en, this message translates to:
  /// **'Dark fabric'**
  String get fabricDark;

  /// No description provided for @modeMove.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get modeMove;

  /// No description provided for @modeMark.
  ///
  /// In en, this message translates to:
  /// **'Mark'**
  String get modeMark;

  /// No description provided for @toolPaint.
  ///
  /// In en, this message translates to:
  /// **'Paint'**
  String get toolPaint;

  /// No description provided for @toolErase.
  ///
  /// In en, this message translates to:
  /// **'Erase'**
  String get toolErase;

  /// No description provided for @toolPick.
  ///
  /// In en, this message translates to:
  /// **'Pick'**
  String get toolPick;

  /// No description provided for @toolProtect.
  ///
  /// In en, this message translates to:
  /// **'Protect'**
  String get toolProtect;

  /// No description provided for @toolUnprotect.
  ///
  /// In en, this message translates to:
  /// **'Unprotect'**
  String get toolUnprotect;

  /// No description provided for @replaceColor.
  ///
  /// In en, this message translates to:
  /// **'Merge into another color'**
  String get replaceColor;

  /// No description provided for @changeThread.
  ///
  /// In en, this message translates to:
  /// **'Change thread'**
  String get changeThread;

  /// No description provided for @selectColor.
  ///
  /// In en, this message translates to:
  /// **'Select color'**
  String get selectColor;

  /// No description provided for @beforeAfter.
  ///
  /// In en, this message translates to:
  /// **'Before / after'**
  String get beforeAfter;

  /// No description provided for @changedStitches.
  ///
  /// In en, this message translates to:
  /// **'Changed stitches: {count}'**
  String changedStitches(Object count);

  /// No description provided for @runCleanup.
  ///
  /// In en, this message translates to:
  /// **'Clean up stray stitches'**
  String get runCleanup;

  /// No description provided for @cleanupResult.
  ///
  /// In en, this message translates to:
  /// **'Cleaned stitches: {count}'**
  String cleanupResult(Object count);

  /// No description provided for @focusColor.
  ///
  /// In en, this message translates to:
  /// **'Focus color'**
  String get focusColor;

  /// No description provided for @allColors.
  ///
  /// In en, this message translates to:
  /// **'All colors'**
  String get allColors;

  /// No description provided for @markRow.
  ///
  /// In en, this message translates to:
  /// **'Row'**
  String get markRow;

  /// No description provided for @remainingLabel.
  ///
  /// In en, this message translates to:
  /// **'Remaining: {count}'**
  String remainingLabel(Object count);

  /// No description provided for @lastPosition.
  ///
  /// In en, this message translates to:
  /// **'Last position: column {x}, row {y}'**
  String lastPosition(Object x, Object y);

  /// No description provided for @projectComplete.
  ///
  /// In en, this message translates to:
  /// **'Pattern complete!'**
  String get projectComplete;

  /// No description provided for @revisionCreated.
  ///
  /// In en, this message translates to:
  /// **'A new revision was created so your progress is kept.'**
  String get revisionCreated;

  /// No description provided for @revisions.
  ///
  /// In en, this message translates to:
  /// **'Revisions'**
  String get revisions;

  /// No description provided for @checkpoints.
  ///
  /// In en, this message translates to:
  /// **'Checkpoints'**
  String get checkpoints;

  /// No description provided for @restoreThis.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreThis;

  /// No description provided for @currentLabel.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get currentLabel;

  /// No description provided for @revisionReason.
  ///
  /// In en, this message translates to:
  /// **'{reason} · {date}'**
  String revisionReason(Object reason, Object date);

  /// No description provided for @reasonCreate.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get reasonCreate;

  /// No description provided for @reasonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edited'**
  String get reasonEdit;

  /// No description provided for @reasonRegenerate.
  ///
  /// In en, this message translates to:
  /// **'Regenerated'**
  String get reasonRegenerate;

  /// No description provided for @reasonResize.
  ///
  /// In en, this message translates to:
  /// **'Resized'**
  String get reasonResize;

  /// No description provided for @reasonCleanup.
  ///
  /// In en, this message translates to:
  /// **'Clean-up'**
  String get reasonCleanup;

  /// No description provided for @reasonRestore.
  ///
  /// In en, this message translates to:
  /// **'Restored'**
  String get reasonRestore;

  /// No description provided for @reasonImport.
  ///
  /// In en, this message translates to:
  /// **'Imported'**
  String get reasonImport;

  /// No description provided for @reasonFirstChange.
  ///
  /// In en, this message translates to:
  /// **'First change'**
  String get reasonFirstChange;

  /// No description provided for @archive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archive;

  /// No description provided for @makeActive.
  ///
  /// In en, this message translates to:
  /// **'Make active'**
  String get makeActive;

  /// No description provided for @markCompleted.
  ///
  /// In en, this message translates to:
  /// **'Mark completed'**
  String get markCompleted;

  /// No description provided for @deleteProject.
  ///
  /// In en, this message translates to:
  /// **'Delete project'**
  String get deleteProject;

  /// No description provided for @deleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}” and all of its progress? This cannot be undone.'**
  String deleteConfirm(Object name);

  /// No description provided for @changeSizeOrColors.
  ///
  /// In en, this message translates to:
  /// **'Change size or colors'**
  String get changeSizeOrColors;

  /// No description provided for @readOnlyHint.
  ///
  /// In en, this message translates to:
  /// **'Pro features are locked. You can still view, mark and back up this project.'**
  String get readOnlyHint;

  /// No description provided for @archivedReadOnly.
  ///
  /// In en, this message translates to:
  /// **'This project is in the archive. You can view it, export the PDF and back it up. Make it active to keep working on it.'**
  String get archivedReadOnly;

  /// No description provided for @zoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get zoomIn;

  /// No description provided for @zoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get zoomOut;

  /// No description provided for @fitView.
  ///
  /// In en, this message translates to:
  /// **'Fit'**
  String get fitView;

  /// No description provided for @keyboardHint.
  ///
  /// In en, this message translates to:
  /// **'Keys: arrows move, + and − zoom, Space marks, Ctrl+Z undo, N next cluster, F full screen, P park thread'**
  String get keyboardHint;

  /// No description provided for @materialsTitle.
  ///
  /// In en, this message translates to:
  /// **'Threads for this pattern'**
  String get materialsTitle;

  /// No description provided for @needLabel.
  ///
  /// In en, this message translates to:
  /// **'Need {m} m'**
  String needLabel(Object m);

  /// No description provided for @statusEnough.
  ///
  /// In en, this message translates to:
  /// **'Enough'**
  String get statusEnough;

  /// No description provided for @statusShort.
  ///
  /// In en, this message translates to:
  /// **'Short by {m} m'**
  String statusShort(Object m);

  /// No description provided for @statusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Amount unknown'**
  String get statusUnknown;

  /// No description provided for @statusNotOwned.
  ///
  /// In en, this message translates to:
  /// **'Not owned'**
  String get statusNotOwned;

  /// No description provided for @buySkeins.
  ///
  /// In en, this message translates to:
  /// **'Buy {count}'**
  String buySkeins(Object count);

  /// No description provided for @capacityUnknown.
  ///
  /// In en, this message translates to:
  /// **'Skein size unknown: count only'**
  String get capacityUnknown;

  /// No description provided for @roughEstimate.
  ///
  /// In en, this message translates to:
  /// **'Rough estimate. Calibrate your thread use for a better figure.'**
  String get roughEstimate;

  /// No description provided for @calibratedEstimate.
  ///
  /// In en, this message translates to:
  /// **'Based on your own calibration.'**
  String get calibratedEstimate;

  /// No description provided for @markOwned.
  ///
  /// In en, this message translates to:
  /// **'I have it'**
  String get markOwned;

  /// No description provided for @markNotOwned.
  ///
  /// In en, this message translates to:
  /// **'I don\'t have it'**
  String get markNotOwned;

  /// No description provided for @setAmount.
  ///
  /// In en, this message translates to:
  /// **'Set amount'**
  String get setAmount;

  /// No description provided for @demoNotice.
  ///
  /// In en, this message translates to:
  /// **'DEMO colors: these are not purchasable thread codes.'**
  String get demoNotice;

  /// No description provided for @screenColorNotice.
  ///
  /// In en, this message translates to:
  /// **'Colors on screen can differ from real thread.'**
  String get screenColorNotice;

  /// No description provided for @exportShoppingCsv.
  ///
  /// In en, this message translates to:
  /// **'Shopping list (CSV)'**
  String get exportShoppingCsv;

  /// No description provided for @totalPrice.
  ///
  /// In en, this message translates to:
  /// **'Known total: {amount}'**
  String totalPrice(Object amount);

  /// No description provided for @priceUnknownItems.
  ///
  /// In en, this message translates to:
  /// **'Items without a price: {count}'**
  String priceUnknownItems(Object count);

  /// No description provided for @noShoppingNeeded.
  ///
  /// In en, this message translates to:
  /// **'Nothing to buy based on known amounts.'**
  String get noShoppingNeeded;

  /// No description provided for @inventoryTitle.
  ///
  /// In en, this message translates to:
  /// **'My threads'**
  String get inventoryTitle;

  /// No description provided for @addFromCatalog.
  ///
  /// In en, this message translates to:
  /// **'Add from catalog'**
  String get addFromCatalog;

  /// No description provided for @importCsv.
  ///
  /// In en, this message translates to:
  /// **'Import CSV'**
  String get importCsv;

  /// No description provided for @undoImport.
  ///
  /// In en, this message translates to:
  /// **'Undo bulk change'**
  String get undoImport;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search code or name'**
  String get searchHint;

  /// No description provided for @ownedLabel.
  ///
  /// In en, this message translates to:
  /// **'Owned'**
  String get ownedLabel;

  /// No description provided for @amountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount (single-strand meters)'**
  String get amountLabel;

  /// No description provided for @amountUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get amountUnknown;

  /// No description provided for @skeinLength.
  ///
  /// In en, this message translates to:
  /// **'Skein length (m)'**
  String get skeinLength;

  /// No description provided for @skeinStrands.
  ///
  /// In en, this message translates to:
  /// **'Strands per skein'**
  String get skeinStrands;

  /// No description provided for @separable.
  ///
  /// In en, this message translates to:
  /// **'Strands can be separated'**
  String get separable;

  /// No description provided for @unitPrice.
  ///
  /// In en, this message translates to:
  /// **'Unit price'**
  String get unitPrice;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currency;

  /// No description provided for @csvPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Import preview'**
  String get csvPreviewTitle;

  /// No description provided for @csvRowsOk.
  ///
  /// In en, this message translates to:
  /// **'Rows ready: {count}'**
  String csvRowsOk(Object count);

  /// No description provided for @csvRowsBad.
  ///
  /// In en, this message translates to:
  /// **'Rows with problems: {count}'**
  String csvRowsBad(Object count);

  /// No description provided for @csvRowsUpdate.
  ///
  /// In en, this message translates to:
  /// **'Already in your list, will be updated: {count}'**
  String csvRowsUpdate(Object count);

  /// No description provided for @csvErrorLine.
  ///
  /// In en, this message translates to:
  /// **'Line {line}: {problem}'**
  String csvErrorLine(Object line, Object problem);

  /// No description provided for @csvErrBrand.
  ///
  /// In en, this message translates to:
  /// **'brand missing'**
  String get csvErrBrand;

  /// No description provided for @csvErrCode.
  ///
  /// In en, this message translates to:
  /// **'code missing'**
  String get csvErrCode;

  /// No description provided for @csvErrColor.
  ///
  /// In en, this message translates to:
  /// **'invalid color “{value}”'**
  String csvErrColor(Object value);

  /// No description provided for @csvErrNumber.
  ///
  /// In en, this message translates to:
  /// **'invalid number'**
  String get csvErrNumber;

  /// No description provided for @csvErrDuplicate.
  ///
  /// In en, this message translates to:
  /// **'duplicate “{value}”'**
  String csvErrDuplicate(Object value);

  /// No description provided for @csvErrColumns.
  ///
  /// In en, this message translates to:
  /// **'wrong column count'**
  String get csvErrColumns;

  /// No description provided for @csvHeaderMissing.
  ///
  /// In en, this message translates to:
  /// **'Column “{name}” is missing. Expected: brand, code, name, hex, lengthM, strands, unitPrice, currency'**
  String csvHeaderMissing(Object name);

  /// No description provided for @csvImported.
  ///
  /// In en, this message translates to:
  /// **'Threads imported: {count}'**
  String csvImported(Object count);

  /// No description provided for @calibration.
  ///
  /// In en, this message translates to:
  /// **'Thread use'**
  String get calibration;

  /// No description provided for @calPer100.
  ///
  /// In en, this message translates to:
  /// **'Length per 100 stitches (m)'**
  String get calPer100;

  /// No description provided for @calStrands.
  ///
  /// In en, this message translates to:
  /// **'Strands used'**
  String get calStrands;

  /// No description provided for @calWaste.
  ///
  /// In en, this message translates to:
  /// **'Waste (%)'**
  String get calWaste;

  /// No description provided for @calBackTravel.
  ///
  /// In en, this message translates to:
  /// **'Back travel factor'**
  String get calBackTravel;

  /// No description provided for @calAllowance.
  ///
  /// In en, this message translates to:
  /// **'Start and end allowance (m)'**
  String get calAllowance;

  /// No description provided for @calNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not calibrated'**
  String get calNotSet;

  /// No description provided for @stitchesPerHour.
  ///
  /// In en, this message translates to:
  /// **'My pace (stitches per hour)'**
  String get stitchesPerHour;

  /// No description provided for @inventoryLimit.
  ///
  /// In en, this message translates to:
  /// **'Free list: {count} of {max}'**
  String inventoryLimit(Object count, Object max);

  /// No description provided for @pdfTitle.
  ///
  /// In en, this message translates to:
  /// **'PDF pattern'**
  String get pdfTitle;

  /// No description provided for @paperSize.
  ///
  /// In en, this message translates to:
  /// **'Paper'**
  String get paperSize;

  /// No description provided for @cellsPerPage.
  ///
  /// In en, this message translates to:
  /// **'Stitches per page'**
  String get cellsPerPage;

  /// No description provided for @largePrint.
  ///
  /// In en, this message translates to:
  /// **'Large print'**
  String get largePrint;

  /// No description provided for @colorCells.
  ///
  /// In en, this message translates to:
  /// **'Colored cells'**
  String get colorCells;

  /// No description provided for @highlightColor.
  ///
  /// In en, this message translates to:
  /// **'Highlight one color'**
  String get highlightColor;

  /// No description provided for @pdfContents.
  ///
  /// In en, this message translates to:
  /// **'Contains: cover, key and {pages, plural, =1{1 chart page} other{{pages} chart pages}}. No photo, location or personal notes.'**
  String pdfContents(int pages);

  /// No description provided for @pdfPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview and share'**
  String get pdfPreview;

  /// No description provided for @pdfPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing the PDF…'**
  String get pdfPreparing;

  /// No description provided for @pdfMissingGlyph.
  ///
  /// In en, this message translates to:
  /// **'A symbol is missing from the PDF font ({symbol}). Export stopped.'**
  String pdfMissingGlyph(Object symbol);

  /// No description provided for @pdfDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate symbols found. Export stopped.'**
  String get pdfDuplicate;

  /// No description provided for @pdfEmpty.
  ///
  /// In en, this message translates to:
  /// **'There are no stitches to export.'**
  String get pdfEmpty;

  /// No description provided for @backupTitle.
  ///
  /// In en, this message translates to:
  /// **'Project backup'**
  String get backupTitle;

  /// No description provided for @backupIncludePhoto.
  ///
  /// In en, this message translates to:
  /// **'Include photo'**
  String get backupIncludePhoto;

  /// No description provided for @threadOptions.
  ///
  /// In en, this message translates to:
  /// **'Options for {thread}'**
  String threadOptions(Object thread);

  /// No description provided for @backupContents.
  ///
  /// In en, this message translates to:
  /// **'Contains: {revisions, plural, =1{1 revision} other{{revisions} revisions}}, grid, marks, palette copy and settings.'**
  String backupContents(int revisions);

  /// No description provided for @backupPhotoIncluded.
  ///
  /// In en, this message translates to:
  /// **'The photo is included.'**
  String get backupPhotoIncluded;

  /// No description provided for @backupPhotoExcluded.
  ///
  /// In en, this message translates to:
  /// **'The original photo is not included (the backup keeps a pattern-sized color preview). To regenerate from the photo later, choose it again.'**
  String get backupPhotoExcluded;

  /// No description provided for @backupExport.
  ///
  /// In en, this message translates to:
  /// **'Export backup'**
  String get backupExport;

  /// No description provided for @backupSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved.'**
  String get backupSaved;

  /// No description provided for @backupImported.
  ///
  /// In en, this message translates to:
  /// **'Imported as a new project: {name}'**
  String backupImported(Object name);

  /// No description provided for @backupImportedArchived.
  ///
  /// In en, this message translates to:
  /// **'Imported to the archive because the free version keeps one active project.'**
  String get backupImportedArchived;

  /// No description provided for @backupErrTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The file is too large.'**
  String get backupErrTooLarge;

  /// No description provided for @backupErrNotArchive.
  ///
  /// In en, this message translates to:
  /// **'This is not a Kanavella backup.'**
  String get backupErrNotArchive;

  /// No description provided for @backupErrManifest.
  ///
  /// In en, this message translates to:
  /// **'The backup has no valid manifest.'**
  String get backupErrManifest;

  /// No description provided for @backupErrVersion.
  ///
  /// In en, this message translates to:
  /// **'This backup was made by a newer version and cannot be opened.'**
  String get backupErrVersion;

  /// No description provided for @backupErrPath.
  ///
  /// In en, this message translates to:
  /// **'The backup contains an invalid file path.'**
  String get backupErrPath;

  /// No description provided for @backupErrIntegrity.
  ///
  /// In en, this message translates to:
  /// **'The backup is damaged (integrity check failed).'**
  String get backupErrIntegrity;

  /// No description provided for @backupErrGrid.
  ///
  /// In en, this message translates to:
  /// **'The backup contains an invalid pattern.'**
  String get backupErrGrid;

  /// No description provided for @backupErrData.
  ///
  /// In en, this message translates to:
  /// **'The backup contains invalid data.'**
  String get backupErrData;

  /// No description provided for @backupUnchanged.
  ///
  /// In en, this message translates to:
  /// **'Your existing projects were not changed.'**
  String get backupUnchanged;

  /// No description provided for @noEntitlementFromBackup.
  ///
  /// In en, this message translates to:
  /// **'Backups never transfer purchases.'**
  String get noEntitlementFromBackup;

  /// No description provided for @textTitle.
  ///
  /// In en, this message translates to:
  /// **'Name or date'**
  String get textTitle;

  /// No description provided for @textLine1.
  ///
  /// In en, this message translates to:
  /// **'Line 1'**
  String get textLine1;

  /// No description provided for @textLine2.
  ///
  /// In en, this message translates to:
  /// **'Line 2 (optional)'**
  String get textLine2;

  /// No description provided for @textSize.
  ///
  /// In en, this message translates to:
  /// **'Letter size'**
  String get textSize;

  /// No description provided for @textSizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get textSizeSmall;

  /// No description provided for @textSizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get textSizeLarge;

  /// No description provided for @textColor.
  ///
  /// In en, this message translates to:
  /// **'Text color'**
  String get textColor;

  /// No description provided for @background.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get background;

  /// No description provided for @backgroundEmpty.
  ///
  /// In en, this message translates to:
  /// **'Leave empty'**
  String get backgroundEmpty;

  /// No description provided for @frame.
  ///
  /// In en, this message translates to:
  /// **'Frame'**
  String get frame;

  /// No description provided for @unsupportedChars.
  ///
  /// In en, this message translates to:
  /// **'These characters are not supported: {chars}'**
  String unsupportedChars(Object chars);

  /// No description provided for @createPattern.
  ///
  /// In en, this message translates to:
  /// **'Create pattern'**
  String get createPattern;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @systemLanguage.
  ///
  /// In en, this message translates to:
  /// **'Device language'**
  String get systemLanguage;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @units.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get units;

  /// No description provided for @unitCm.
  ///
  /// In en, this message translates to:
  /// **'cm'**
  String get unitCm;

  /// No description provided for @unitInch.
  ///
  /// In en, this message translates to:
  /// **'in'**
  String get unitInch;

  /// No description provided for @proStatus.
  ///
  /// In en, this message translates to:
  /// **'Pro'**
  String get proStatus;

  /// No description provided for @proActive.
  ///
  /// In en, this message translates to:
  /// **'Pro is active'**
  String get proActive;

  /// No description provided for @freeVersion.
  ///
  /// In en, this message translates to:
  /// **'Free version'**
  String get freeVersion;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// No description provided for @privacyText.
  ///
  /// In en, this message translates to:
  /// **'No account, no ads and no remote photo processing. Photos, patterns and notes never leave your device unless you share them yourself. They are never sent to analytics or error reports.'**
  String get privacyText;

  /// No description provided for @catalogSources.
  ///
  /// In en, this message translates to:
  /// **'Thread catalog sources'**
  String get catalogSources;

  /// No description provided for @licenses.
  ///
  /// In en, this message translates to:
  /// **'Open-source licenses'**
  String get licenses;

  /// No description provided for @errorStorage.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Free some space and try again. Your previous data is unchanged.'**
  String get errorStorage;

  /// No description provided for @completeHint.
  ///
  /// In en, this message translates to:
  /// **'Every stitch is marked. Move it to completed projects?'**
  String get completeHint;

  /// No description provided for @noSourcePhoto.
  ///
  /// In en, this message translates to:
  /// **'No photo is stored for this project. Choose the photo again to continue.'**
  String get noSourcePhoto;

  /// No description provided for @checkpointHint.
  ///
  /// In en, this message translates to:
  /// **'Saved automatically before big changes. Restoring creates a new revision.'**
  String get checkpointHint;

  /// No description provided for @demoCatalogSource.
  ///
  /// In en, this message translates to:
  /// **'{count} original demo colors made for Kanavella ({date}). They are not real thread codes and cannot be bought.'**
  String demoCatalogSource(Object count, Object date);

  /// No description provided for @fontSource.
  ///
  /// In en, this message translates to:
  /// **'PDF font: Noto Sans, SIL Open Font License 1.1. Pixel letters: original Kanavella font.'**
  String get fontSource;

  /// No description provided for @pdfKey.
  ///
  /// In en, this message translates to:
  /// **'Key'**
  String get pdfKey;

  /// No description provided for @pdfSymbol.
  ///
  /// In en, this message translates to:
  /// **'Symbol'**
  String get pdfSymbol;

  /// No description provided for @pdfBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get pdfBrand;

  /// No description provided for @pdfCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get pdfCode;

  /// No description provided for @pdfName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get pdfName;

  /// No description provided for @pdfStitches.
  ///
  /// In en, this message translates to:
  /// **'Stitches'**
  String get pdfStitches;

  /// No description provided for @pdfColors.
  ///
  /// In en, this message translates to:
  /// **'Colors'**
  String get pdfColors;

  /// No description provided for @pdfStitchesUnit.
  ///
  /// In en, this message translates to:
  /// **'stitches'**
  String get pdfStitchesUnit;

  /// No description provided for @pdfPageOf.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {total}'**
  String pdfPageOf(Object page, Object total);

  /// No description provided for @pdfChartPage.
  ///
  /// In en, this message translates to:
  /// **'Chart {index} / {total}'**
  String pdfChartPage(Object index, Object total);

  /// No description provided for @pdfColumnsRows.
  ///
  /// In en, this message translates to:
  /// **'Columns {c0}–{c1} · Rows {r0}–{r1}'**
  String pdfColumnsRows(Object c0, Object c1, Object r0, Object r1);

  /// No description provided for @pdfPageMap.
  ///
  /// In en, this message translates to:
  /// **'Chart pages'**
  String get pdfPageMap;

  /// No description provided for @pdfPageShort.
  ///
  /// In en, this message translates to:
  /// **'p. {page}'**
  String pdfPageShort(Object page);

  /// No description provided for @pdfCreatedWith.
  ///
  /// In en, this message translates to:
  /// **'Created with Kanavella'**
  String get pdfCreatedWith;

  /// No description provided for @pdfHighlightOf.
  ///
  /// In en, this message translates to:
  /// **'Highlighted: {color}'**
  String pdfHighlightOf(Object color);

  /// No description provided for @pdfSaved.
  ///
  /// In en, this message translates to:
  /// **'PDF saved.'**
  String get pdfSaved;

  /// No description provided for @pdfNoPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview is not available here. You can still save or share the PDF.'**
  String get pdfNoPreview;

  /// No description provided for @focusProtect.
  ///
  /// In en, this message translates to:
  /// **'Protect focus area'**
  String get focusProtect;

  /// No description provided for @focusHint.
  ///
  /// In en, this message translates to:
  /// **'Drag the frame over eyes, a face or text and pinch to resize it. Clean-up never changes the stitches inside.'**
  String get focusHint;

  /// No description provided for @moveImage.
  ///
  /// In en, this message translates to:
  /// **'Move photo'**
  String get moveImage;

  /// No description provided for @moveFocus.
  ///
  /// In en, this message translates to:
  /// **'Move frame'**
  String get moveFocus;

  /// No description provided for @focusActive.
  ///
  /// In en, this message translates to:
  /// **'Focus area protected'**
  String get focusActive;

  /// No description provided for @focusRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove focus area'**
  String get focusRemove;

  /// No description provided for @resultOutdated.
  ///
  /// In en, this message translates to:
  /// **'The settings changed. The patterns shown belong to the previous settings.'**
  String get resultOutdated;

  /// No description provided for @updatePreview.
  ///
  /// In en, this message translates to:
  /// **'Update preview'**
  String get updatePreview;

  /// No description provided for @shortCodesLabel.
  ///
  /// In en, this message translates to:
  /// **'Not enough thread: {count}'**
  String shortCodesLabel(Object count);

  /// No description provided for @unknownCodesLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount unknown: {count}'**
  String unknownCodesLabel(Object count);

  /// No description provided for @groupMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing colors'**
  String get groupMissing;

  /// No description provided for @groupShort.
  ///
  /// In en, this message translates to:
  /// **'Not enough thread'**
  String get groupShort;

  /// No description provided for @groupUnknown.
  ///
  /// In en, this message translates to:
  /// **'Amount unknown'**
  String get groupUnknown;

  /// No description provided for @groupEnough.
  ///
  /// In en, this message translates to:
  /// **'Enough'**
  String get groupEnough;

  /// No description provided for @shoppingUncertain.
  ///
  /// In en, this message translates to:
  /// **'Some amounts are unknown, so it is not certain that you have enough. Enter amounts to check.'**
  String get shoppingUncertain;

  /// No description provided for @errorFileRead.
  ///
  /// In en, this message translates to:
  /// **'The file could not be read. Check that it is still available and that access is allowed.'**
  String get errorFileRead;

  /// No description provided for @backupOmitted.
  ///
  /// In en, this message translates to:
  /// **'Oldest revisions left out because of the size limit: {count}'**
  String backupOmitted(Object count);

  /// No description provided for @a11yCell.
  ///
  /// In en, this message translates to:
  /// **'Row {row}, column {col}'**
  String a11yCell(Object row, Object col);

  /// No description provided for @a11yEmpty.
  ///
  /// In en, this message translates to:
  /// **'empty'**
  String get a11yEmpty;

  /// No description provided for @a11yDone.
  ///
  /// In en, this message translates to:
  /// **'done'**
  String get a11yDone;

  /// No description provided for @a11yLeft.
  ///
  /// In en, this message translates to:
  /// **'Go left'**
  String get a11yLeft;

  /// No description provided for @a11yRight.
  ///
  /// In en, this message translates to:
  /// **'Go right'**
  String get a11yRight;

  /// No description provided for @a11yUp.
  ///
  /// In en, this message translates to:
  /// **'Go up'**
  String get a11yUp;

  /// No description provided for @a11yDown.
  ///
  /// In en, this message translates to:
  /// **'Go down'**
  String get a11yDown;

  /// No description provided for @markRowN.
  ///
  /// In en, this message translates to:
  /// **'Mark row {n}'**
  String markRowN(Object n);

  /// No description provided for @unmarkRowN.
  ///
  /// In en, this message translates to:
  /// **'Unmark row {n}'**
  String unmarkRowN(Object n);

  /// No description provided for @recrop.
  ///
  /// In en, this message translates to:
  /// **'Change crop'**
  String get recrop;

  /// No description provided for @errorEngine.
  ///
  /// In en, this message translates to:
  /// **'The pattern could not be created. Try a smaller size or fewer colors.'**
  String get errorEngine;

  /// No description provided for @startupError.
  ///
  /// In en, this message translates to:
  /// **'Kanavella could not open its data. Check that the device has free space and try again. Your saved data was not changed.'**
  String get startupError;

  /// No description provided for @saveFailedBanner.
  ///
  /// In en, this message translates to:
  /// **'Your latest changes are not saved yet. Free some space on the device and keep the app open.'**
  String get saveFailedBanner;

  /// No description provided for @dataSetAside.
  ///
  /// In en, this message translates to:
  /// **'The saved data file was damaged and could not be read, so Kanavella started empty. The damaged file was kept on the device. You can restore your projects from a backup.'**
  String get dataSetAside;

  /// No description provided for @colorSource.
  ///
  /// In en, this message translates to:
  /// **'Colors to use'**
  String get colorSource;

  /// No description provided for @colorSourceDemo.
  ///
  /// In en, this message translates to:
  /// **'Demo colors'**
  String get colorSourceDemo;

  /// No description provided for @colorSourceOwn.
  ///
  /// In en, this message translates to:
  /// **'My list ({count})'**
  String colorSourceOwn(Object count);

  /// No description provided for @colorSourceOwnHint.
  ///
  /// In en, this message translates to:
  /// **'Only the colors of threads you added yourself are used.'**
  String get colorSourceOwnHint;

  /// No description provided for @csvOwnHint.
  ///
  /// In en, this message translates to:
  /// **'Add your own thread brand with “Add several” (codes and colors) or a CSV file (brand, code, name, hex). Patterns can then use those colors instead of the demo colors.'**
  String get csvOwnHint;

  /// No description provided for @csvMarkOwned.
  ///
  /// In en, this message translates to:
  /// **'I have these threads'**
  String get csvMarkOwned;

  /// No description provided for @csvMarkOwnedHint.
  ///
  /// In en, this message translates to:
  /// **'Turn off to add them only as a color list.'**
  String get csvMarkOwnedHint;

  /// No description provided for @policyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get policyTitle;

  /// No description provided for @policyDate.
  ///
  /// In en, this message translates to:
  /// **'Last updated: {date}'**
  String policyDate(Object date);

  /// No description provided for @policySummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'In short'**
  String get policySummaryTitle;

  /// No description provided for @policySummaryBody.
  ///
  /// In en, this message translates to:
  /// **'Kanavella works on your device. There is no account, no advertising, no analytics and no tracking. The developer does not receive your photos, patterns or any other personal data.'**
  String get policySummaryBody;

  /// No description provided for @policyPhotosTitle.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get policyPhotosTitle;

  /// No description provided for @policyPhotosBody.
  ///
  /// In en, this message translates to:
  /// **'You choose each photo with the system picker; the app has no access to the rest of your gallery. The photo is converted on the device. Only a small cropped copy without location data is stored with the project. The whole photo is kept only if you turn that option on.'**
  String get policyPhotosBody;

  /// No description provided for @policyStorageTitle.
  ///
  /// In en, this message translates to:
  /// **'What is stored on the device'**
  String get policyStorageTitle;

  /// No description provided for @policyStorageBody.
  ///
  /// In en, this message translates to:
  /// **'Projects, stitch marks (with their day and order), your thread list, settings and the status of a Pro purchase. Deleting a project deletes its data. Removing the app, or clearing the site data in the web version, deletes everything.'**
  String get policyStorageBody;

  /// No description provided for @policySharingTitle.
  ///
  /// In en, this message translates to:
  /// **'Sharing and backups'**
  String get policySharingTitle;

  /// No description provided for @policySharingBody.
  ///
  /// In en, this message translates to:
  /// **'Images, videos, PDFs and backup files leave the app only when you save or share them, and go only where you send them. A PDF contains no photo, location or notes. A progress video shows only the pattern and, unless you turn them off, the date and percentage. On Android the app data is excluded from Google cloud backup. On iPhone and iPad it can be part of your own device backup, depending on your Apple settings.'**
  String get policySharingBody;

  /// No description provided for @policyPurchaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Purchases'**
  String get policyPurchaseTitle;

  /// No description provided for @policyPurchaseBody.
  ///
  /// In en, this message translates to:
  /// **'Pro and design packs are bought through Google Play or the App Store. The store processes the payment under its own privacy policy. The app receives only the product, the transaction number and the status, and keeps them on the device. It never sees your card details. This is the only reason the mobile app uses a network connection.'**
  String get policyPurchaseBody;

  /// No description provided for @policyWebTitle.
  ///
  /// In en, this message translates to:
  /// **'Web version'**
  String get policyWebTitle;

  /// No description provided for @policyWebBody.
  ///
  /// In en, this message translates to:
  /// **'Photos and projects stay in your browser\'s storage and are not uploaded. Like any website, the server that delivers the app can keep ordinary technical access logs, such as the IP address.'**
  String get policyWebBody;

  /// No description provided for @policyRightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your rights, and children'**
  String get policyRightsTitle;

  /// No description provided for @policyRightsBody.
  ///
  /// In en, this message translates to:
  /// **'Because the developer holds no personal data about you, you control it entirely: you can export, change or delete it in the app. The app is not aimed at children and collects no data from anyone, children included.'**
  String get policyRightsBody;

  /// No description provided for @policyContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Questions and changes'**
  String get policyContactTitle;

  /// No description provided for @policyContactStore.
  ///
  /// In en, this message translates to:
  /// **'For questions, use the developer contact shown on the app\'s store page. If this policy changes, the new version appears here with a new date.'**
  String get policyContactStore;

  /// No description provided for @policyContactMail.
  ///
  /// In en, this message translates to:
  /// **'Questions: {contact}. If this policy changes, the new version appears here with a new date.'**
  String policyContactMail(Object contact);

  /// No description provided for @noneOwnedHint.
  ///
  /// In en, this message translates to:
  /// **'None of the threads in your list is marked as owned. Mark the ones you have.'**
  String get noneOwnedHint;

  /// No description provided for @sampleProjectName.
  ///
  /// In en, this message translates to:
  /// **'Parrot'**
  String get sampleProjectName;

  /// No description provided for @modeArea.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get modeArea;

  /// No description provided for @nextCluster.
  ///
  /// In en, this message translates to:
  /// **'Next cluster'**
  String get nextCluster;

  /// No description provided for @fullScreen.
  ///
  /// In en, this message translates to:
  /// **'Full screen'**
  String get fullScreen;

  /// No description provided for @exitFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Exit full screen'**
  String get exitFullScreen;

  /// No description provided for @workedToday.
  ///
  /// In en, this message translates to:
  /// **'Today: {today} · Last 7 days: {week}'**
  String workedToday(Object today, Object week);

  /// No description provided for @timerStart.
  ///
  /// In en, this message translates to:
  /// **'Start timer'**
  String get timerStart;

  /// No description provided for @timerStop.
  ///
  /// In en, this message translates to:
  /// **'Stop · {time}'**
  String timerStop(Object time);

  /// No description provided for @timerHint.
  ///
  /// In en, this message translates to:
  /// **'Use the timer and the remaining time is worked out from your own pace.'**
  String get timerHint;

  /// No description provided for @measuredPace.
  ///
  /// In en, this message translates to:
  /// **'Your measured pace: {count} stitches per hour'**
  String measuredPace(Object count);

  /// No description provided for @keepScreenOn.
  ///
  /// In en, this message translates to:
  /// **'Keep the screen on while stitching'**
  String get keepScreenOn;

  /// No description provided for @keepScreenOnHint.
  ///
  /// In en, this message translates to:
  /// **'Only on the Stitch tab. After 15 minutes without a touch the screen behaves as usual.'**
  String get keepScreenOnHint;

  /// No description provided for @clearColor.
  ///
  /// In en, this message translates to:
  /// **'Leave this color unstitched'**
  String get clearColor;

  /// No description provided for @clearColorHint.
  ///
  /// In en, this message translates to:
  /// **'{count} stitches are left out and the fabric shows there. You can undo this.'**
  String clearColorHint(Object count);

  /// No description provided for @photoAdjust.
  ///
  /// In en, this message translates to:
  /// **'Photo adjustments'**
  String get photoAdjust;

  /// No description provided for @adjustBrightness.
  ///
  /// In en, this message translates to:
  /// **'Brightness'**
  String get adjustBrightness;

  /// No description provided for @adjustContrast.
  ///
  /// In en, this message translates to:
  /// **'Contrast'**
  String get adjustContrast;

  /// No description provided for @adjustSaturation.
  ///
  /// In en, this message translates to:
  /// **'Saturation'**
  String get adjustSaturation;

  /// No description provided for @adjustHint.
  ///
  /// In en, this message translates to:
  /// **'Only affects the pattern colors; your photo stays unchanged.'**
  String get adjustHint;

  /// No description provided for @resetAdjust.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetAdjust;

  /// No description provided for @imageTitle.
  ///
  /// In en, this message translates to:
  /// **'Share as image'**
  String get imageTitle;

  /// No description provided for @imageHint.
  ///
  /// In en, this message translates to:
  /// **'Shows only the pattern; your photo and the project name are not in the image.'**
  String get imageHint;

  /// No description provided for @imageProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get imageProgress;

  /// No description provided for @imageSaved.
  ///
  /// In en, this message translates to:
  /// **'Image saved.'**
  String get imageSaved;

  /// No description provided for @backupSuggest.
  ///
  /// In en, this message translates to:
  /// **'You have marked {count} stitches in “{name}” since the last backup.'**
  String backupSuggest(Object count, Object name);

  /// No description provided for @backupNow.
  ///
  /// In en, this message translates to:
  /// **'Back up'**
  String get backupNow;

  /// No description provided for @backupLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get backupLater;

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get exportCsv;

  /// No description provided for @listSaved.
  ///
  /// In en, this message translates to:
  /// **'List saved.'**
  String get listSaved;

  /// No description provided for @csvOwnedInFile.
  ///
  /// In en, this message translates to:
  /// **'Which threads you have and how much is taken from the file.'**
  String get csvOwnedInFile;

  /// No description provided for @menuBackupAll.
  ///
  /// In en, this message translates to:
  /// **'Back up all projects'**
  String get menuBackupAll;

  /// No description provided for @backupScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backupScreenTitle;

  /// No description provided for @backupAllTitle.
  ///
  /// In en, this message translates to:
  /// **'All projects in one file'**
  String get backupAllTitle;

  /// No description provided for @backupAllIntro.
  ///
  /// In en, this message translates to:
  /// **'Your projects, marks and thread list are saved in one file. When you change phones, restore the file on the new one.'**
  String get backupAllIntro;

  /// No description provided for @backupAllContents.
  ///
  /// In en, this message translates to:
  /// **'Contains: {projects, plural, =1{1 project} other{{projects} projects}}, {threads, plural, =1{1 thread} other{{threads} threads}}.'**
  String backupAllContents(num projects, num threads);

  /// No description provided for @backupAllPhotos.
  ///
  /// In en, this message translates to:
  /// **'Include photos'**
  String get backupAllPhotos;

  /// No description provided for @backupAllPhotosOn.
  ///
  /// In en, this message translates to:
  /// **'The photos are included; the file gets larger.'**
  String get backupAllPhotosOn;

  /// No description provided for @backupAllPhotosOff.
  ///
  /// In en, this message translates to:
  /// **'The original photos are not included.'**
  String get backupAllPhotosOff;

  /// No description provided for @backupAllRun.
  ///
  /// In en, this message translates to:
  /// **'Back up all'**
  String get backupAllRun;

  /// No description provided for @backupAllPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing: {done} / {total}'**
  String backupAllPreparing(Object done, Object total);

  /// No description provided for @backupAllSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved: {projects, plural, =1{1 project} other{{projects} projects}}, {size}.'**
  String backupAllSaved(num projects, Object size);

  /// No description provided for @backupAllFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not be read and is not in the backup: {names}'**
  String backupAllFailed(Object names);

  /// No description provided for @backupAllPhotosOmitted.
  ///
  /// In en, this message translates to:
  /// **'Projects saved without their photo because of the size limit: {count}'**
  String backupAllPhotosOmitted(Object count);

  /// No description provided for @backupAllTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Your projects do not fit in one file. Back up the large ones separately from their Share tab.'**
  String get backupAllTooLarge;

  /// No description provided for @backupAllEmpty.
  ///
  /// In en, this message translates to:
  /// **'There are no projects to back up.'**
  String get backupAllEmpty;

  /// No description provided for @backupSuggestMany.
  ///
  /// In en, this message translates to:
  /// **'You have marked many new stitches in {count} projects since the last backup.'**
  String backupSuggestMany(Object count);

  /// No description provided for @restoreIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose the backup file of one project or of all projects. The projects on this device do not change.'**
  String get restoreIntro;

  /// No description provided for @restoreSetDate.
  ///
  /// In en, this message translates to:
  /// **'Backup date: {date}'**
  String restoreSetDate(Object date);

  /// No description provided for @restoreSetIntro.
  ///
  /// In en, this message translates to:
  /// **'What you select is added as new projects. The projects on this device do not change.'**
  String get restoreSetIntro;

  /// No description provided for @restoreSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get restoreSelectAll;

  /// No description provided for @restoreOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Already on this device ({progress}).'**
  String restoreOnDevice(Object progress);

  /// No description provided for @restoreDamaged.
  ///
  /// In en, this message translates to:
  /// **'Its copy in the file is damaged and cannot be restored.'**
  String get restoreDamaged;

  /// No description provided for @restoreThreads.
  ///
  /// In en, this message translates to:
  /// **'Thread list'**
  String get restoreThreads;

  /// No description provided for @restoreThreadsNew.
  ///
  /// In en, this message translates to:
  /// **'Threads missing from your list are added: {count}. Existing ones do not change.'**
  String restoreThreadsNew(Object count);

  /// No description provided for @restoreThreadsNone.
  ///
  /// In en, this message translates to:
  /// **'All of these threads are already in your list.'**
  String get restoreThreadsNone;

  /// No description provided for @restoreLimitProjects.
  ///
  /// In en, this message translates to:
  /// **'The free version keeps one active project; the others are added to the archive and nothing is lost.'**
  String get restoreLimitProjects;

  /// No description provided for @restoreLimitThreads.
  ///
  /// In en, this message translates to:
  /// **'The free version keeps up to {count} threads; the rest are not added.'**
  String restoreLimitThreads(Object count);

  /// No description provided for @restoreProFirst.
  ///
  /// In en, this message translates to:
  /// **'If you bought Pro, restore your purchase first.'**
  String get restoreProFirst;

  /// No description provided for @restoreRun.
  ///
  /// In en, this message translates to:
  /// **'Restore selected'**
  String get restoreRun;

  /// No description provided for @restoreRunning.
  ///
  /// In en, this message translates to:
  /// **'Restoring: {done} / {total}'**
  String restoreRunning(Object done, Object total);

  /// No description provided for @restoreDone.
  ///
  /// In en, this message translates to:
  /// **'Projects restored: {count}'**
  String restoreDone(Object count);

  /// No description provided for @restoreDoneArchived.
  ///
  /// In en, this message translates to:
  /// **'Added to the archive because of the free limit: {count}'**
  String restoreDoneArchived(Object count);

  /// No description provided for @restoreDoneThreads.
  ///
  /// In en, this message translates to:
  /// **'Threads added: {count}'**
  String restoreDoneThreads(Object count);

  /// No description provided for @restoreThreadsSkipped.
  ///
  /// In en, this message translates to:
  /// **'Threads not added because of the free limit: {count}'**
  String restoreThreadsSkipped(Object count);

  /// No description provided for @restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not be restored: {names}'**
  String restoreFailed(Object names);

  /// No description provided for @parkThread.
  ///
  /// In en, this message translates to:
  /// **'Park thread'**
  String get parkThread;

  /// No description provided for @parkHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the stitch where you will continue; the thread is marked there.'**
  String get parkHint;

  /// No description provided for @parkOnlyOpen.
  ///
  /// In en, this message translates to:
  /// **'Choose a stitch that is not done yet.'**
  String get parkOnlyOpen;

  /// No description provided for @parkOnlyFocus.
  ///
  /// In en, this message translates to:
  /// **'Color focus is on: only the focused color can be parked.'**
  String get parkOnlyFocus;

  /// No description provided for @parkedThreads.
  ///
  /// In en, this message translates to:
  /// **'Parked threads'**
  String get parkedThreads;

  /// No description provided for @parkedHint.
  ///
  /// In en, this message translates to:
  /// **'The marker disappears when you mark the stitch.'**
  String get parkedHint;

  /// No description provided for @parkRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove marker'**
  String get parkRemove;

  /// No description provided for @a11yParked.
  ///
  /// In en, this message translates to:
  /// **'thread parked here'**
  String get a11yParked;

  /// No description provided for @showAllCount.
  ///
  /// In en, this message translates to:
  /// **'Show all ({count})'**
  String showAllCount(Object count);

  /// No description provided for @padAdd.
  ///
  /// In en, this message translates to:
  /// **'Add space'**
  String get padAdd;

  /// No description provided for @padHint.
  ///
  /// In en, this message translates to:
  /// **'The whole photo stays; the rest of the frame becomes empty space. Drag and pinch to place it.'**
  String get padHint;

  /// No description provided for @paddedAreas.
  ///
  /// In en, this message translates to:
  /// **'Added space'**
  String get paddedAreas;

  /// No description provided for @maxHeight.
  ///
  /// In en, this message translates to:
  /// **'Maximum height ({unit})'**
  String maxHeight(Object unit);

  /// No description provided for @maxHeightHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to limit only the width.'**
  String get maxHeightHint;

  /// No description provided for @limitTooSmall.
  ///
  /// In en, this message translates to:
  /// **'The pattern does not fit this size: it needs a width of at least {count} stitches.'**
  String limitTooSmall(Object count);

  /// No description provided for @frameSize.
  ///
  /// In en, this message translates to:
  /// **'Frame size'**
  String get frameSize;

  /// No description provided for @frameSizeHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the visible inner size of the frame. The pattern will not exceed it.'**
  String get frameSizeHint;

  /// No description provided for @physicalHeight.
  ///
  /// In en, this message translates to:
  /// **'Height ({unit})'**
  String physicalHeight(Object unit);

  /// No description provided for @swapSides.
  ///
  /// In en, this message translates to:
  /// **'Swap width and height'**
  String get swapSides;

  /// No description provided for @sizeRange.
  ///
  /// In en, this message translates to:
  /// **'Enter a value from {min} to {max} {unit}.'**
  String sizeRange(Object min, Object max, Object unit);

  /// No description provided for @filmTitle.
  ///
  /// In en, this message translates to:
  /// **'Progress video'**
  String get filmTitle;

  /// No description provided for @filmHint.
  ///
  /// In en, this message translates to:
  /// **'Your stitches appear in the order you made them. Only the pattern is shown; your photo and the project name are not in the video.'**
  String get filmHint;

  /// No description provided for @filmEmpty.
  ///
  /// In en, this message translates to:
  /// **'As you mark stitches, their order is recorded and the video takes shape here.'**
  String get filmEmpty;

  /// No description provided for @filmWatch.
  ///
  /// In en, this message translates to:
  /// **'Watch the video'**
  String get filmWatch;

  /// No description provided for @filmPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get filmPlay;

  /// No description provided for @filmPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get filmPause;

  /// No description provided for @filmReplay.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get filmReplay;

  /// No description provided for @filmPosition.
  ///
  /// In en, this message translates to:
  /// **'Position in the video'**
  String get filmPosition;

  /// No description provided for @filmSquare.
  ///
  /// In en, this message translates to:
  /// **'Square'**
  String get filmSquare;

  /// No description provided for @filmTall.
  ///
  /// In en, this message translates to:
  /// **'Vertical'**
  String get filmTall;

  /// No description provided for @filmSeconds.
  ///
  /// In en, this message translates to:
  /// **'{count} sec'**
  String filmSeconds(Object count);

  /// No description provided for @filmSample.
  ///
  /// In en, this message translates to:
  /// **'Sample · {count} sec'**
  String filmSample(Object count);

  /// No description provided for @filmCaption.
  ///
  /// In en, this message translates to:
  /// **'Show date and percentage'**
  String get filmCaption;

  /// No description provided for @filmPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String filmPercent(Object percent);

  /// No description provided for @filmEarlier.
  ///
  /// In en, this message translates to:
  /// **'Stitches whose order is not known are there from the start of the video: {count}.'**
  String filmEarlier(Object count);

  /// No description provided for @filmFreeNote.
  ///
  /// In en, this message translates to:
  /// **'You can watch every length here. The free version saves the {count}-second sample; longer videos in high resolution need Pro.'**
  String filmFreeNote(Object count);

  /// No description provided for @filmPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing the video… Keep the app open.'**
  String get filmPreparing;

  /// No description provided for @filmSaved.
  ///
  /// In en, this message translates to:
  /// **'Video saved.'**
  String get filmSaved;

  /// No description provided for @filmFailed.
  ///
  /// In en, this message translates to:
  /// **'The video could not be prepared. Keep the app open and try again.'**
  String get filmFailed;

  /// No description provided for @filmUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This browser cannot create a video file. You can watch the video here.'**
  String get filmUnsupported;

  /// No description provided for @paywallReasonVideo.
  ///
  /// In en, this message translates to:
  /// **'Longer progress videos in high resolution need Pro.'**
  String get paywallReasonVideo;

  /// No description provided for @benefitVideo.
  ///
  /// In en, this message translates to:
  /// **'Progress video up to 60 seconds'**
  String get benefitVideo;

  /// No description provided for @framedTitle.
  ///
  /// In en, this message translates to:
  /// **'See it framed'**
  String get framedTitle;

  /// No description provided for @framedHint.
  ///
  /// In en, this message translates to:
  /// **'The pattern is shown finished and drawn to scale. Your photo and the project name are not in the picture.'**
  String get framedHint;

  /// No description provided for @framedView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get framedView;

  /// No description provided for @framedClose.
  ///
  /// In en, this message translates to:
  /// **'Close up'**
  String get framedClose;

  /// No description provided for @framedWall.
  ///
  /// In en, this message translates to:
  /// **'In a room'**
  String get framedWall;

  /// No description provided for @framedMugScale.
  ///
  /// In en, this message translates to:
  /// **'The mug beside it is {size} tall.'**
  String framedMugScale(String size);

  /// No description provided for @framedSofaScale.
  ///
  /// In en, this message translates to:
  /// **'The sofa below it is {size} wide.'**
  String framedSofaScale(String size);

  /// No description provided for @framedAuto.
  ///
  /// In en, this message translates to:
  /// **'To fit the pattern'**
  String get framedAuto;

  /// No description provided for @framedInner.
  ///
  /// In en, this message translates to:
  /// **'Inner size: {size}'**
  String framedInner(String size);

  /// No description provided for @framedOuter.
  ///
  /// In en, this message translates to:
  /// **'Outer size: {size}'**
  String framedOuter(String size);

  /// No description provided for @framedMat.
  ///
  /// In en, this message translates to:
  /// **'Mat board'**
  String get framedMat;

  /// No description provided for @framedNoMat.
  ///
  /// In en, this message translates to:
  /// **'There is no room for a mat in this size.'**
  String get framedNoMat;

  /// No description provided for @framedLightWood.
  ///
  /// In en, this message translates to:
  /// **'Light wood'**
  String get framedLightWood;

  /// No description provided for @framedDarkWood.
  ///
  /// In en, this message translates to:
  /// **'Dark wood'**
  String get framedDarkWood;

  /// No description provided for @framedBlack.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get framedBlack;

  /// No description provided for @framedWhite.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get framedWhite;

  /// No description provided for @framedWallColor.
  ///
  /// In en, this message translates to:
  /// **'Wall'**
  String get framedWallColor;

  /// No description provided for @framedWallLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get framedWallLight;

  /// No description provided for @framedWallGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get framedWallGreen;

  /// No description provided for @framedWallDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get framedWallDark;

  /// No description provided for @framedFabric.
  ///
  /// In en, this message translates to:
  /// **'Fabric'**
  String get framedFabric;

  /// No description provided for @bulkTitle.
  ///
  /// In en, this message translates to:
  /// **'Add several'**
  String get bulkTitle;

  /// No description provided for @bulkHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the colors you have or type their codes. Every mark is saved right away.'**
  String get bulkHint;

  /// No description provided for @bulkCodes.
  ///
  /// In en, this message translates to:
  /// **'Thread codes'**
  String get bulkCodes;

  /// No description provided for @bulkExample.
  ///
  /// In en, this message translates to:
  /// **'Example: {example}'**
  String bulkExample(String example);

  /// No description provided for @bulkMark.
  ///
  /// In en, this message translates to:
  /// **'Mark codes'**
  String get bulkMark;

  /// No description provided for @bulkMarked.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{These codes are already marked} =1{1 thread marked} other{{count} threads marked}}'**
  String bulkMarked(int count);

  /// No description provided for @bulkUnmarked.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 thread unmarked} other{{count} threads unmarked}}'**
  String bulkUnmarked(int count);

  /// No description provided for @bulkNotFound.
  ///
  /// In en, this message translates to:
  /// **'Not in this color list: {codes}'**
  String bulkNotFound(String codes);

  /// No description provided for @bulkOtherHint.
  ///
  /// In en, this message translates to:
  /// **'Demo colors are not real thread codes. Use “Other brand” to add the codes of your own brand with their colors.'**
  String get bulkOtherHint;

  /// No description provided for @bulkOtherBrand.
  ///
  /// In en, this message translates to:
  /// **'Other brand'**
  String get bulkOtherBrand;

  /// No description provided for @bulkBrandName.
  ///
  /// In en, this message translates to:
  /// **'Brand name'**
  String get bulkBrandName;

  /// No description provided for @bulkPending.
  ///
  /// In en, this message translates to:
  /// **'Codes that need a color ({count})'**
  String bulkPending(int count);

  /// No description provided for @bulkPendingHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a code and pick its color; only then is it added to your list.'**
  String get bulkPendingHint;

  /// No description provided for @bulkPickColor.
  ///
  /// In en, this message translates to:
  /// **'Pick a color for {code}'**
  String bulkPickColor(String code);

  /// No description provided for @bulkAll.
  ///
  /// In en, this message translates to:
  /// **'Mark all'**
  String get bulkAll;

  /// No description provided for @bulkNone.
  ///
  /// In en, this message translates to:
  /// **'Clear marks'**
  String get bulkNone;

  /// No description provided for @bulkCount.
  ///
  /// In en, this message translates to:
  /// **'Owned: {owned} of {total}'**
  String bulkCount(int owned, int total);

  /// No description provided for @colorHue.
  ///
  /// In en, this message translates to:
  /// **'Hue'**
  String get colorHue;

  /// No description provided for @colorLightness.
  ///
  /// In en, this message translates to:
  /// **'Lightness'**
  String get colorLightness;

  /// No description provided for @colorHex.
  ///
  /// In en, this message translates to:
  /// **'Color code (#RRGGBB)'**
  String get colorHex;

  /// No description provided for @materialsAllOwned.
  ///
  /// In en, this message translates to:
  /// **'I have all of these'**
  String get materialsAllOwned;

  /// No description provided for @portraitTitle.
  ///
  /// In en, this message translates to:
  /// **'Portrait template'**
  String get portraitTitle;

  /// No description provided for @portraitActive.
  ///
  /// In en, this message translates to:
  /// **'Template: {shape}'**
  String portraitActive(String shape);

  /// No description provided for @portraitHint.
  ///
  /// In en, this message translates to:
  /// **'Only the part of the photo inside the shape is stitched. You can add a name and a date below it.'**
  String get portraitHint;

  /// No description provided for @portraitShape.
  ///
  /// In en, this message translates to:
  /// **'Shape'**
  String get portraitShape;

  /// No description provided for @portraitFull.
  ///
  /// In en, this message translates to:
  /// **'Rectangle'**
  String get portraitFull;

  /// No description provided for @portraitOval.
  ///
  /// In en, this message translates to:
  /// **'Oval'**
  String get portraitOval;

  /// No description provided for @portraitCircle.
  ///
  /// In en, this message translates to:
  /// **'Circle'**
  String get portraitCircle;

  /// No description provided for @portraitHeart.
  ///
  /// In en, this message translates to:
  /// **'Heart'**
  String get portraitHeart;

  /// No description provided for @portraitArch.
  ///
  /// In en, this message translates to:
  /// **'Arch'**
  String get portraitArch;

  /// No description provided for @portraitName.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get portraitName;

  /// No description provided for @portraitDate.
  ///
  /// In en, this message translates to:
  /// **'Date or 2nd line (optional)'**
  String get portraitDate;

  /// No description provided for @portraitMotif.
  ///
  /// In en, this message translates to:
  /// **'Motif beside the text'**
  String get portraitMotif;

  /// No description provided for @portraitMotifNone.
  ///
  /// In en, this message translates to:
  /// **'No motif'**
  String get portraitMotifNone;

  /// No description provided for @portraitPaw.
  ///
  /// In en, this message translates to:
  /// **'Paw'**
  String get portraitPaw;

  /// No description provided for @portraitFlower.
  ///
  /// In en, this message translates to:
  /// **'Flower'**
  String get portraitFlower;

  /// No description provided for @portraitStar.
  ///
  /// In en, this message translates to:
  /// **'Star'**
  String get portraitStar;

  /// No description provided for @portraitOutline.
  ///
  /// In en, this message translates to:
  /// **'Line around the shape'**
  String get portraitOutline;

  /// No description provided for @portraitInk.
  ///
  /// In en, this message translates to:
  /// **'Color of text, motif and line'**
  String get portraitInk;

  /// No description provided for @portraitInkHint.
  ///
  /// In en, this message translates to:
  /// **'If the allowed threads do not include this color, the closest one is used.'**
  String get portraitInkHint;

  /// No description provided for @portraitRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove template'**
  String get portraitRemove;

  /// No description provided for @portraitEditText.
  ///
  /// In en, this message translates to:
  /// **'Change the template text'**
  String get portraitEditText;

  /// No description provided for @portraitCropHint.
  ///
  /// In en, this message translates to:
  /// **'Place the photo inside the shape: drag and zoom.'**
  String get portraitCropHint;

  /// No description provided for @portraitOutside.
  ///
  /// In en, this message translates to:
  /// **'Outside the shape'**
  String get portraitOutside;

  /// No description provided for @portraitTextTooSmall.
  ///
  /// In en, this message translates to:
  /// **'The text does not fit this size. The pattern needs at least {width} × {height} stitches, or shorten the text.'**
  String portraitTextTooSmall(int width, int height);

  /// No description provided for @portraitTextTooLong.
  ///
  /// In en, this message translates to:
  /// **'The text does not fit even the largest pattern with this crop. Shorten it or choose a wider crop.'**
  String get portraitTextTooLong;

  /// No description provided for @portraitResize.
  ///
  /// In en, this message translates to:
  /// **'Change size to {width} × {height}'**
  String portraitResize(int width, int height);

  /// No description provided for @portraitMotifDropped.
  ///
  /// In en, this message translates to:
  /// **'The motif was left out because it does not fit beside the text at this size.'**
  String get portraitMotifDropped;

  /// No description provided for @designsTitle.
  ///
  /// In en, this message translates to:
  /// **'Ready-made designs'**
  String get designsTitle;

  /// No description provided for @designsIntro.
  ///
  /// In en, this message translates to:
  /// **'Original designs drawn for Kanavella. One in each pack is free, and you can add a name and a date to any of them.'**
  String get designsIntro;

  /// No description provided for @packCount.
  ///
  /// In en, this message translates to:
  /// **'Designs: {count}'**
  String packCount(Object count);

  /// No description provided for @packOwned.
  ///
  /// In en, this message translates to:
  /// **'Unlocked'**
  String get packOwned;

  /// No description provided for @packUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock pack'**
  String get packUnlock;

  /// No description provided for @packBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy pack · {price}'**
  String packBuy(Object price);

  /// No description provided for @designFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get designFree;

  /// No description provided for @designLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get designLocked;

  /// No description provided for @designText.
  ///
  /// In en, this message translates to:
  /// **'Add a name or date (optional)'**
  String get designText;

  /// No description provided for @designLine2.
  ///
  /// In en, this message translates to:
  /// **'Line 2'**
  String get designLine2;

  /// No description provided for @designTextTooLong.
  ///
  /// In en, this message translates to:
  /// **'This word is too long for the design. Shorten it or split it with a space.'**
  String get designTextTooLong;

  /// No description provided for @designMerged.
  ///
  /// In en, this message translates to:
  /// **'Your color list has few similar colors, so some shades became the same thread: {count}'**
  String designMerged(Object count);

  /// No description provided for @packBenefitDesigns.
  ///
  /// In en, this message translates to:
  /// **'Original designs: {count}, each up to 60 × 60 stitches'**
  String packBenefitDesigns(Object count);

  /// No description provided for @packBenefitText.
  ///
  /// In en, this message translates to:
  /// **'Add a name and a date below the design'**
  String get packBenefitText;

  /// No description provided for @packBenefitPro.
  ///
  /// In en, this message translates to:
  /// **'Works without Pro. Packs and Pro are sold separately; neither includes the other.'**
  String get packBenefitPro;

  /// No description provided for @packNoStore.
  ///
  /// In en, this message translates to:
  /// **'Purchases aren\'t available in the browser. You can use the free designs here and preview the others.'**
  String get packNoStore;

  /// No description provided for @purchasePackSuccess.
  ///
  /// In en, this message translates to:
  /// **'Pack unlocked. Thank you!'**
  String get purchasePackSuccess;

  /// No description provided for @purchasePackRefunded.
  ///
  /// In en, this message translates to:
  /// **'The pack was locked after a refund. The projects you made are kept.'**
  String get purchasePackRefunded;

  /// No description provided for @purchaseRestoredSame.
  ///
  /// In en, this message translates to:
  /// **'Your purchases are already active.'**
  String get purchaseRestoredSame;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en', 'es', 'pt', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'pt':
      return AppLocalizationsPt();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
