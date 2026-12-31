// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Kanavella';

  @override
  String get tagline => 'Sticke deine Erinnerungen.';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get ok => 'OK';

  @override
  String get save => 'Speichern';

  @override
  String get delete => 'Löschen';

  @override
  String get close => 'Schließen';

  @override
  String get next => 'Weiter';

  @override
  String get undo => 'Rückgängig';

  @override
  String get redo => 'Wiederholen';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get apply => 'Übernehmen';

  @override
  String get rename => 'Umbenennen';

  @override
  String get share => 'Teilen';

  @override
  String get saveToDevice => 'Auf Gerät speichern';

  @override
  String errorGeneric(Object detail) {
    return 'Etwas ist schiefgelaufen: $detail';
  }

  @override
  String get cancelled => 'Abgebrochen';

  @override
  String get testLabel => 'TEST';

  @override
  String get homeContinue => 'Weitersticken';

  @override
  String get homeNewFromPhoto => 'Foto wählen';

  @override
  String get homeNewText => 'Name oder Datum';

  @override
  String get homeTrySample => 'Beispiel ausprobieren';

  @override
  String get homeSampleFree => 'Papagei · 60 × 40 · kostenlos';

  @override
  String get homeSamplePro => 'Papagei · 84 × 56 · Pro-Demo';

  @override
  String get homeSampleNote =>
      'Beispiele zählen nicht als dein aktives Projekt.';

  @override
  String get homeProjects => 'Projekte';

  @override
  String get homeArchive => 'Fertig und archiviert';

  @override
  String get homeEmpty =>
      'Noch keine Projekte. Starte mit einem Foto, einem Namen oder einem Beispiel.';

  @override
  String lastBackup(Object date) {
    return 'Letzte Sicherung: $date';
  }

  @override
  String get neverBackedUp => 'Noch nicht gesichert';

  @override
  String progressPercent(Object percent) {
    return '$percent % erledigt';
  }

  @override
  String percentValue(Object value) {
    return '$value %';
  }

  @override
  String get noStitchesToDo => 'Keine Stiche zu sticken';

  @override
  String stitchesLabel(Object count) {
    return 'Stiche: $count';
  }

  @override
  String colorsLabel(Object count) {
    return 'Farben: $count';
  }

  @override
  String sizeLabel(Object w, Object h) {
    return '$w × $h Stiche';
  }

  @override
  String get sampleBadge => 'Beispiel';

  @override
  String get archivedBadge => 'Archiviert';

  @override
  String get completedBadge => 'Fertig';

  @override
  String get menuInventory => 'Meine Garne';

  @override
  String get menuSettings => 'Einstellungen';

  @override
  String get menuRestoreBackup => 'Sicherung wiederherstellen';

  @override
  String get webStorageWarning =>
      'Browserdaten können jederzeit gelöscht werden. Exportiere regelmäßig Sicherungen.';

  @override
  String get deviceOnlyNote =>
      'Alles bleibt auf diesem Gerät. Ein Prüfpunkt auf dem Gerät schützt nicht vor Geräteverlust: exportiere eine Sicherung.';

  @override
  String get cropTitle => 'Zuschneiden';

  @override
  String get rotateLeft => 'Nach links drehen';

  @override
  String get rotateRight => 'Nach rechts drehen';

  @override
  String get aspectFree => 'Original';

  @override
  String get transparentAreas => 'Transparente Bereiche';

  @override
  String get transparentEmpty => 'Leer lassen';

  @override
  String get transparentFill => 'Mit Farbe füllen';

  @override
  String get keepFullSource => 'Das ganze Foto behalten';

  @override
  String get keepFullSourceHint =>
      'Standardmäßig aus. So kannst du den Zuschnitt später ändern. Die Kopie enthält keine Standortdaten und bleibt auf diesem Gerät.';

  @override
  String get colorProfileAssumed =>
      'Dieses Foto hat ein Farbprofil, das nicht umgerechnet werden konnte; sRGB wurde angenommen.';

  @override
  String imageTooLarge(Object size) {
    return 'Dieses Bild ist zu groß ($size). Wähle ein kleineres.';
  }

  @override
  String get imageUnsupported =>
      'Nicht unterstütztes Bildformat. Verwende JPEG, PNG oder WebP.';

  @override
  String get imageCorrupt => 'Das Bild konnte nicht gelesen werden.';

  @override
  String get readingPhoto => 'Foto wird gelesen …';

  @override
  String get cropHint =>
      'Zum Ausrichten ziehen und zoomen. Das Foto wird nie verzerrt.';

  @override
  String get setupTitle => 'Stoff und Größe';

  @override
  String get fabricCount => 'Stoffdichte';

  @override
  String get countCustom => 'Eigene';

  @override
  String countValue(Object count) {
    return '$count ct';
  }

  @override
  String get sizeByStitches => 'Stiche';

  @override
  String get sizeByPhysical => 'Fertige Breite';

  @override
  String get widthStitches => 'Breite (Stiche)';

  @override
  String physicalWidth(Object unit) {
    return 'Breite ($unit)';
  }

  @override
  String get noExceed => 'Diese Größe nicht überschreiten';

  @override
  String actualSize(Object w, Object h, Object unit) {
    return 'Tatsächlich: $w × $h $unit';
  }

  @override
  String margin(Object unit) {
    return 'Rand je Seite ($unit)';
  }

  @override
  String get patternSizeLabel => 'Motivgröße';

  @override
  String get fabricCutLabel => 'Stoffzuschnitt';

  @override
  String get shoppingLabel => 'Einkaufsvorschlag';

  @override
  String get maxColors => 'Farben';

  @override
  String get cleanup => 'Einzelstich-Bereinigung';

  @override
  String get cleanupDetailed => 'Detailliert';

  @override
  String get cleanupBalanced => 'Ausgewogen';

  @override
  String get cleanupEasy => 'Einfach';

  @override
  String get optionsTitle => 'Optionen vergleichen';

  @override
  String get modeDetailed => 'Detailliert';

  @override
  String get modeEconomic => 'Sparsam';

  @override
  String get modeOwned => 'Meine Garne';

  @override
  String get modeDetailedHint => 'Beste Übereinstimmung aus allen Farben';

  @override
  String modeEconomicHint(Object n) {
    return 'Startet mit deinen Garnen, fügt bis zu $n neue Codes hinzu';
  }

  @override
  String get modeOwnedHint => 'Nur Garne, die du als vorhanden markiert hast';

  @override
  String newCodesLabel(Object count) {
    return 'Neue Codes: $count';
  }

  @override
  String isolatedLabel(Object count) {
    return 'Einzelstiche: $count';
  }

  @override
  String rowChangesLabel(Object count) {
    return 'Farbwechsel entlang der Reihen: $count';
  }

  @override
  String deltaDetails(Object mean, Object p95) {
    return 'ΔE00 Mittel $mean · 95. Perzentil $p95';
  }

  @override
  String uniqueColorsNote(Object count) {
    return 'Das Bild hat nur $count verschiedene Farben.';
  }

  @override
  String get inventoryEmptyHint =>
      'Deine Garnliste ist leer. Füge Garne hinzu oder nutze die Beispielpalette.';

  @override
  String get addThreads => 'Garne hinzufügen';

  @override
  String get useSamplePalette => 'Beispielpalette nutzen';

  @override
  String get generating => 'Muster wird erstellt …';

  @override
  String get stageSampling => 'Foto wird abgetastet';

  @override
  String get stageQuantizing => 'Farben werden reduziert';

  @override
  String get stageMatching => 'Garne werden zugeordnet';

  @override
  String get stageCleaning => 'Bereinigung';

  @override
  String get useThisOption => 'Diese Option verwenden';

  @override
  String get proPreview => 'Pro-Vorschau';

  @override
  String get projectName => 'Projektname';

  @override
  String get defaultProjectName => 'Mein Muster';

  @override
  String get economicNewLimit => 'Erlaubte neue Codes';

  @override
  String get details => 'Details';

  @override
  String timeEstimate(Object hours) {
    return 'Etwa $hours h bei deinem Tempo';
  }

  @override
  String get paywallTitle => 'Kanavella Pro';

  @override
  String paywallReasonSize(Object max) {
    return 'Muster mit mehr als $max Stichen pro Seite brauchen Pro.';
  }

  @override
  String paywallReasonColors(Object max) {
    return 'Mehr als $max Farben brauchen Pro.';
  }

  @override
  String get paywallReasonProjects =>
      'Die kostenlose Version hat ein aktives Projekt. Fertige Projekte bleiben im Archiv lesbar.';

  @override
  String paywallReasonInventory(Object max) {
    return 'Die kostenlose Garnliste fasst $max Einträge.';
  }

  @override
  String get paywallReasonPalette =>
      'Sparsame und Meine-Garne-Paletten zu speichern braucht Pro.';

  @override
  String get paywallReasonCleanup =>
      'Einfache Bereinigung und Schutzmaske brauchen Pro.';

  @override
  String get paywallReasonPdf =>
      'Großdruck, Farbhervorhebung und Einkaufs-CSV brauchen Pro.';

  @override
  String get benefitSize => 'Bis zu 500 × 500 Stiche';

  @override
  String get benefitColors => 'Bis zu 120 Farben';

  @override
  String get benefitUnlimited => 'Keine feste Grenze für Projekte oder Garne';

  @override
  String get benefitPalettes => 'Sparsame und Meine-Garne-Paletten';

  @override
  String get benefitCleanup => 'Schutzmaske und einfache Bereinigung';

  @override
  String get benefitPdf => 'Großdruck, Farbhervorhebung, Einkaufs-CSV';

  @override
  String get paywallOneTime => 'Einmaliger Kauf. Kein Abo.';

  @override
  String buyPro(Object price) {
    return 'Pro kaufen · $price';
  }

  @override
  String get restorePurchases => 'Käufe wiederherstellen';

  @override
  String get fitToFree => 'Auf kostenlose Grenzen reduzieren und weiter';

  @override
  String get notNow => 'Nicht jetzt';

  @override
  String archiveAndContinue(Object name) {
    return '„$name“ archivieren und weiter';
  }

  @override
  String get purchasePending =>
      'Zahlung ausstehend. Deine Arbeit bleibt unverändert.';

  @override
  String get purchaseFailed =>
      'Kauf fehlgeschlagen. Deine Arbeit bleibt unverändert.';

  @override
  String get purchaseCancelled =>
      'Kauf abgebrochen. Deine Arbeit bleibt unverändert.';

  @override
  String get purchaseSuccess => 'Pro freigeschaltet. Danke!';

  @override
  String get purchaseRestoredNone => 'Kein Kauf zum Wiederherstellen gefunden.';

  @override
  String get purchaseUnavailable =>
      'Der Store ist gerade nicht erreichbar. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get paywallNoStore =>
      'Im Browser sind keine Käufe möglich. Du kannst die Pro-Funktionen hier ansehen. Ein Kauf in der mobilen App gilt nur für diese App.';

  @override
  String get purchaseNotConfigured =>
      'Das Store-Produkt ist noch nicht eingerichtet. In diesem Build sind keine Käufe möglich.';

  @override
  String get purchaseRefunded =>
      'Pro wurde nach einer Erstattung entfernt. Deine Projekte und Markierungen bleiben erhalten.';

  @override
  String get testStoreLabel => 'TEST-Kauf · keine echte Zahlung';

  @override
  String get testOutcome => 'Testergebnis';

  @override
  String get tabPreview => 'Vorschau';

  @override
  String get tabEdit => 'Bearbeiten';

  @override
  String get tabStitch => 'Sticken';

  @override
  String get tabMaterials => 'Material';

  @override
  String get tabShare => 'Teilen';

  @override
  String get viewPhoto => 'Foto';

  @override
  String get viewColors => 'Farben';

  @override
  String get viewSymbols => 'Symbole';

  @override
  String get viewFabric => 'Gestickt';

  @override
  String get viewHoop => 'Stickrahmen';

  @override
  String get fabricLight => 'Heller Stoff';

  @override
  String get fabricDark => 'Dunkler Stoff';

  @override
  String get modeMove => 'Bewegen';

  @override
  String get modeMark => 'Markieren';

  @override
  String get toolPaint => 'Malen';

  @override
  String get toolErase => 'Löschen';

  @override
  String get toolPick => 'Aufnehmen';

  @override
  String get toolProtect => 'Schützen';

  @override
  String get toolUnprotect => 'Schutz aufheben';

  @override
  String get replaceColor => 'Mit anderer Farbe zusammenführen';

  @override
  String get changeThread => 'Garn ändern';

  @override
  String get selectColor => 'Farbe wählen';

  @override
  String get beforeAfter => 'Vorher / nachher';

  @override
  String changedStitches(Object count) {
    return 'Geänderte Stiche: $count';
  }

  @override
  String get runCleanup => 'Einzelstiche bereinigen';

  @override
  String cleanupResult(Object count) {
    return 'Bereinigte Stiche: $count';
  }

  @override
  String get focusColor => 'Farbe fokussieren';

  @override
  String get allColors => 'Alle Farben';

  @override
  String get markRow => 'Reihe';

  @override
  String remainingLabel(Object count) {
    return 'Übrig: $count';
  }

  @override
  String lastPosition(Object x, Object y) {
    return 'Letzte Position: Spalte $x, Reihe $y';
  }

  @override
  String get projectComplete => 'Muster fertig!';

  @override
  String get revisionCreated =>
      'Eine neue Version wurde angelegt, damit dein Fortschritt erhalten bleibt.';

  @override
  String get revisions => 'Versionen';

  @override
  String get checkpoints => 'Prüfpunkte';

  @override
  String get restoreThis => 'Wiederherstellen';

  @override
  String get currentLabel => 'Aktuell';

  @override
  String revisionReason(Object reason, Object date) {
    return '$reason · $date';
  }

  @override
  String get reasonCreate => 'Erstellt';

  @override
  String get reasonEdit => 'Bearbeitet';

  @override
  String get reasonRegenerate => 'Neu erzeugt';

  @override
  String get reasonResize => 'Größe geändert';

  @override
  String get reasonCleanup => 'Bereinigung';

  @override
  String get reasonRestore => 'Wiederhergestellt';

  @override
  String get reasonImport => 'Importiert';

  @override
  String get reasonFirstChange => 'Erste Änderung';

  @override
  String get archive => 'Archivieren';

  @override
  String get makeActive => 'Aktivieren';

  @override
  String get markCompleted => 'Als fertig markieren';

  @override
  String get deleteProject => 'Projekt löschen';

  @override
  String deleteConfirm(Object name) {
    return '„$name“ mit allem Fortschritt löschen? Das kann nicht rückgängig gemacht werden.';
  }

  @override
  String get changeSizeOrColors => 'Größe oder Farben ändern';

  @override
  String get readOnlyHint =>
      'Pro-Funktionen sind gesperrt. Du kannst dieses Projekt weiter ansehen, markieren und sichern.';

  @override
  String get archivedReadOnly =>
      'Dieses Projekt liegt im Archiv. Du kannst es ansehen, als PDF exportieren und sichern. Aktiviere es, um daran weiterzuarbeiten.';

  @override
  String get zoomIn => 'Vergrößern';

  @override
  String get zoomOut => 'Verkleinern';

  @override
  String get fitView => 'Einpassen';

  @override
  String get keyboardHint =>
      'Tasten: Pfeile bewegen, + und − zoomen, Leertaste markiert, Strg+Z macht rückgängig, N nächste Gruppe, F Vollbild, P parkt den Faden';

  @override
  String get materialsTitle => 'Garne für dieses Muster';

  @override
  String needLabel(Object m) {
    return 'Bedarf $m m';
  }

  @override
  String get statusEnough => 'Genug';

  @override
  String statusShort(Object m) {
    return 'Es fehlen $m m';
  }

  @override
  String get statusUnknown => 'Menge unbekannt';

  @override
  String get statusNotOwned => 'Nicht vorhanden';

  @override
  String buySkeins(Object count) {
    return '$count kaufen';
  }

  @override
  String get capacityUnknown => 'Docken-Größe unbekannt: nur Stichzahl';

  @override
  String get roughEstimate =>
      'Grobe Schätzung. Kalibriere deinen Garnverbrauch für einen besseren Wert.';

  @override
  String get calibratedEstimate => 'Basierend auf deiner Kalibrierung.';

  @override
  String get markOwned => 'Habe ich';

  @override
  String get markNotOwned => 'Habe ich nicht';

  @override
  String get setAmount => 'Menge eingeben';

  @override
  String get demoNotice => 'DEMO-Farben: keine käuflichen Garnnummern.';

  @override
  String get screenColorNotice =>
      'Farben auf dem Bildschirm können vom echten Garn abweichen.';

  @override
  String get exportShoppingCsv => 'Einkaufsliste (CSV)';

  @override
  String totalPrice(Object amount) {
    return 'Bekannte Summe: $amount';
  }

  @override
  String priceUnknownItems(Object count) {
    return 'Posten ohne Preis: $count';
  }

  @override
  String get noShoppingNeeded => 'Nach bekannten Mengen ist nichts zu kaufen.';

  @override
  String get inventoryTitle => 'Meine Garne';

  @override
  String get addFromCatalog => 'Aus Katalog hinzufügen';

  @override
  String get importCsv => 'CSV importieren';

  @override
  String get undoImport => 'Sammeländerung rückgängig machen';

  @override
  String get searchHint => 'Code oder Name suchen';

  @override
  String get ownedLabel => 'Vorhanden';

  @override
  String get amountLabel => 'Menge (einfädige Meter)';

  @override
  String get amountUnknown => 'Unbekannt';

  @override
  String get skeinLength => 'Dockenlänge (m)';

  @override
  String get skeinStrands => 'Fäden pro Docke';

  @override
  String get separable => 'Fäden sind teilbar';

  @override
  String get unitPrice => 'Stückpreis';

  @override
  String get currency => 'Währung';

  @override
  String get csvPreviewTitle => 'Import-Vorschau';

  @override
  String csvRowsOk(Object count) {
    return 'Importierbare Zeilen: $count';
  }

  @override
  String csvRowsBad(Object count) {
    return 'Zeilen mit Problemen: $count';
  }

  @override
  String csvRowsUpdate(Object count) {
    return 'Bereits in deiner Liste, wird aktualisiert: $count';
  }

  @override
  String csvErrorLine(Object line, Object problem) {
    return 'Zeile $line: $problem';
  }

  @override
  String get csvErrBrand => 'Marke fehlt';

  @override
  String get csvErrCode => 'Code fehlt';

  @override
  String csvErrColor(Object value) {
    return 'ungültige Farbe „$value“';
  }

  @override
  String get csvErrNumber => 'ungültige Zahl';

  @override
  String csvErrDuplicate(Object value) {
    return 'doppelt „$value“';
  }

  @override
  String get csvErrColumns => 'falsche Spaltenzahl';

  @override
  String csvHeaderMissing(Object name) {
    return 'Spalte „$name“ fehlt. Erwartet: brand, code, name, hex, lengthM, strands, unitPrice, currency';
  }

  @override
  String csvImported(Object count) {
    return 'Importierte Garne: $count';
  }

  @override
  String get calibration => 'Garnverbrauch';

  @override
  String get calPer100 => 'Länge pro 100 Stiche (m)';

  @override
  String get calStrands => 'Verwendete Fäden';

  @override
  String get calWaste => 'Verschnitt (%)';

  @override
  String get calBackTravel => 'Rückseitenfaktor';

  @override
  String get calAllowance => 'Anfangs- und Endzugabe (m)';

  @override
  String get calNotSet => 'Nicht kalibriert';

  @override
  String get stitchesPerHour => 'Mein Tempo (Stiche pro Stunde)';

  @override
  String inventoryLimit(Object count, Object max) {
    return 'Kostenlose Liste: $count von $max';
  }

  @override
  String get pdfTitle => 'PDF-Muster';

  @override
  String get paperSize => 'Papier';

  @override
  String get cellsPerPage => 'Stiche pro Seite';

  @override
  String get largePrint => 'Großdruck';

  @override
  String get colorCells => 'Farbige Kästchen';

  @override
  String get highlightColor => 'Eine Farbe hervorheben';

  @override
  String pdfContents(int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: '$pages Musterseiten',
      one: '1 Musterseite',
    );
    return 'Enthält: Deckblatt, Legende und $_temp0. Kein Foto, kein Ort, keine persönlichen Notizen.';
  }

  @override
  String get pdfPreview => 'Vorschau und Teilen';

  @override
  String get pdfPreparing => 'PDF wird erstellt…';

  @override
  String pdfMissingGlyph(Object symbol) {
    return 'Ein Symbol fehlt in der PDF-Schrift ($symbol). Export gestoppt.';
  }

  @override
  String get pdfDuplicate => 'Doppelte Symbole gefunden. Export gestoppt.';

  @override
  String get pdfEmpty => 'Es gibt keine Stiche zum Exportieren.';

  @override
  String get backupTitle => 'Projektsicherung';

  @override
  String get backupIncludePhoto => 'Foto einschließen';

  @override
  String threadOptions(Object thread) {
    return 'Optionen für $thread';
  }

  @override
  String backupContents(int revisions) {
    String _temp0 = intl.Intl.pluralLogic(
      revisions,
      locale: localeName,
      other: '$revisions Versionen',
      one: '1 Version',
    );
    return 'Enthält: $_temp0, Raster, Markierungen, Palettenkopie und Einstellungen.';
  }

  @override
  String get backupPhotoIncluded => 'Das Foto ist enthalten.';

  @override
  String get backupPhotoExcluded =>
      'Das Originalfoto ist nicht enthalten (die Sicherung behält eine Farbvorschau in Mustergröße). Um später aus dem Foto neu zu erzeugen, wähle es erneut.';

  @override
  String get backupExport => 'Sicherung exportieren';

  @override
  String get backupSaved => 'Sicherung gespeichert.';

  @override
  String backupImported(Object name) {
    return 'Als neues Projekt importiert: $name';
  }

  @override
  String get backupImportedArchived =>
      'Ins Archiv importiert, da die kostenlose Version ein aktives Projekt hat.';

  @override
  String get backupErrTooLarge => 'Die Datei ist zu groß.';

  @override
  String get backupErrNotArchive => 'Dies ist keine Kanavella-Sicherung.';

  @override
  String get backupErrManifest => 'Die Sicherung hat kein gültiges Manifest.';

  @override
  String get backupErrVersion =>
      'Diese Sicherung stammt von einer neueren App-Version und kann nicht geöffnet werden.';

  @override
  String get backupErrPath =>
      'Die Sicherung enthält einen ungültigen Dateipfad.';

  @override
  String get backupErrIntegrity =>
      'Die Sicherung ist beschädigt (Integritätsprüfung fehlgeschlagen).';

  @override
  String get backupErrGrid => 'Die Sicherung enthält ein ungültiges Muster.';

  @override
  String get backupErrData => 'Die Sicherung enthält ungültige Daten.';

  @override
  String get backupUnchanged =>
      'Deine vorhandenen Projekte wurden nicht verändert.';

  @override
  String get noEntitlementFromBackup => 'Sicherungen übertragen nie Käufe.';

  @override
  String get textTitle => 'Name oder Datum';

  @override
  String get textLine1 => 'Zeile 1';

  @override
  String get textLine2 => 'Zeile 2 (optional)';

  @override
  String get textSize => 'Buchstabengröße';

  @override
  String get textSizeSmall => 'Klein';

  @override
  String get textSizeLarge => 'Groß';

  @override
  String get textColor => 'Textfarbe';

  @override
  String get background => 'Hintergrund';

  @override
  String get backgroundEmpty => 'Leer lassen';

  @override
  String get frame => 'Rahmen';

  @override
  String unsupportedChars(Object chars) {
    return 'Diese Zeichen werden nicht unterstützt: $chars';
  }

  @override
  String get createPattern => 'Muster erstellen';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get language => 'Sprache';

  @override
  String get systemLanguage => 'Gerätesprache';

  @override
  String get appearance => 'Darstellung';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get units => 'Einheiten';

  @override
  String get unitCm => 'cm';

  @override
  String get unitInch => 'Zoll';

  @override
  String get proStatus => 'Pro';

  @override
  String get proActive => 'Pro ist aktiv';

  @override
  String get freeVersion => 'Kostenlose Version';

  @override
  String get privacy => 'Datenschutz';

  @override
  String get privacyText =>
      'Kein Konto, keine Werbung, keine Fotoverarbeitung auf Servern. Fotos, Muster und Notizen verlassen dein Gerät nur, wenn du sie selbst teilst. Sie werden nie an Analyse- oder Fehlerberichte gesendet.';

  @override
  String get catalogSources => 'Quellen des Garnkatalogs';

  @override
  String get licenses => 'Open-Source-Lizenzen';

  @override
  String get errorStorage =>
      'Speichern nicht möglich. Schaffe etwas Platz und versuche es erneut. Deine bisherigen Daten sind unverändert.';

  @override
  String get completeHint =>
      'Alle Stiche sind markiert. Zu den fertigen Projekten verschieben?';

  @override
  String get noSourcePhoto =>
      'Für dieses Projekt ist kein Foto gespeichert. Wähle das Foto erneut aus, um fortzufahren.';

  @override
  String get checkpointHint =>
      'Wird vor großen Änderungen automatisch gespeichert. Wiederherstellen erzeugt eine neue Version.';

  @override
  String demoCatalogSource(Object count, Object date) {
    return '$count originale Demo-Farben für Kanavella ($date). Keine echten Garnnummern, nicht käuflich.';
  }

  @override
  String get fontSource =>
      'PDF-Schrift: Noto Sans, SIL Open Font License 1.1. Pixelbuchstaben: eigene Kanavella-Schrift.';

  @override
  String get pdfKey => 'Legende';

  @override
  String get pdfSymbol => 'Symbol';

  @override
  String get pdfBrand => 'Marke';

  @override
  String get pdfCode => 'Code';

  @override
  String get pdfName => 'Name';

  @override
  String get pdfStitches => 'Stiche';

  @override
  String get pdfColors => 'Farben';

  @override
  String get pdfStitchesUnit => 'Stiche';

  @override
  String pdfPageOf(Object page, Object total) {
    return 'Seite $page von $total';
  }

  @override
  String pdfChartPage(Object index, Object total) {
    return 'Zählvorlage $index / $total';
  }

  @override
  String pdfColumnsRows(Object c0, Object c1, Object r0, Object r1) {
    return 'Spalten $c0–$c1 · Reihen $r0–$r1';
  }

  @override
  String get pdfPageMap => 'Seitenübersicht';

  @override
  String pdfPageShort(Object page) {
    return 'S. $page';
  }

  @override
  String get pdfCreatedWith => 'Erstellt mit Kanavella';

  @override
  String pdfHighlightOf(Object color) {
    return 'Hervorgehoben: $color';
  }

  @override
  String get pdfSaved => 'PDF gespeichert.';

  @override
  String get pdfNoPreview =>
      'Die Vorschau ist hier nicht verfügbar. Du kannst das PDF trotzdem speichern oder teilen.';

  @override
  String get focusProtect => 'Fokusbereich schützen';

  @override
  String get focusHint =>
      'Zieh den Rahmen über Augen, Gesicht oder Schrift und ändere die Größe mit zwei Fingern. Die Bereinigung ändert die Stiche darin nicht.';

  @override
  String get moveImage => 'Foto verschieben';

  @override
  String get moveFocus => 'Rahmen verschieben';

  @override
  String get focusActive => 'Fokusbereich geschützt';

  @override
  String get focusRemove => 'Fokusbereich entfernen';

  @override
  String get resultOutdated =>
      'Die Einstellungen wurden geändert. Die gezeigten Muster gehören zu den vorherigen Einstellungen.';

  @override
  String get updatePreview => 'Vorschau aktualisieren';

  @override
  String shortCodesLabel(Object count) {
    return 'Zu wenig Garn: $count';
  }

  @override
  String unknownCodesLabel(Object count) {
    return 'Menge unbekannt: $count';
  }

  @override
  String get groupMissing => 'Fehlende Farben';

  @override
  String get groupShort => 'Zu wenig Garn';

  @override
  String get groupUnknown => 'Menge unbekannt';

  @override
  String get groupEnough => 'Ausreichend';

  @override
  String get shoppingUncertain =>
      'Einige Mengen sind unbekannt, daher ist nicht sicher, ob das Garn reicht. Gib die Mengen ein, um es zu prüfen.';

  @override
  String get errorFileRead =>
      'Die Datei konnte nicht gelesen werden. Prüfe, ob sie noch vorhanden und der Zugriff erlaubt ist.';

  @override
  String backupOmitted(Object count) {
    return 'Wegen der Größenbegrenzung ausgelassene älteste Versionen: $count';
  }

  @override
  String a11yCell(Object row, Object col) {
    return 'Reihe $row, Spalte $col';
  }

  @override
  String get a11yEmpty => 'leer';

  @override
  String get a11yDone => 'fertig';

  @override
  String get a11yLeft => 'Nach links';

  @override
  String get a11yRight => 'Nach rechts';

  @override
  String get a11yUp => 'Nach oben';

  @override
  String get a11yDown => 'Nach unten';

  @override
  String markRowN(Object n) {
    return 'Reihe $n markieren';
  }

  @override
  String unmarkRowN(Object n) {
    return 'Markierung von Reihe $n aufheben';
  }

  @override
  String get recrop => 'Zuschnitt ändern';

  @override
  String get errorEngine =>
      'Das Muster konnte nicht erstellt werden. Versuche eine kleinere Größe oder weniger Farben.';

  @override
  String get startupError =>
      'Kanavella konnte die Daten nicht öffnen. Prüfe, ob auf dem Gerät Speicher frei ist, und versuche es erneut. Deine gespeicherten Daten wurden nicht verändert.';

  @override
  String get saveFailedBanner =>
      'Deine letzten Änderungen sind noch nicht gespeichert. Schaffe Platz auf dem Gerät und lass die App geöffnet.';

  @override
  String get dataSetAside =>
      'Die gespeicherte Datei war beschädigt und nicht lesbar. Kanavella ist daher leer gestartet. Die beschädigte Datei wurde auf dem Gerät behalten. Du kannst deine Projekte aus einer Sicherung wiederherstellen.';

  @override
  String get colorSource => 'Verwendete Farben';

  @override
  String get colorSourceDemo => 'Demo-Farben';

  @override
  String colorSourceOwn(Object count) {
    return 'Meine Liste ($count)';
  }

  @override
  String get colorSourceOwnHint =>
      'Es werden nur die Farben der Garne verwendet, die du selbst hinzugefügt hast.';

  @override
  String get csvOwnHint =>
      'Füge deine eigene Garnmarke über „Mehrere hinzufügen“ (Codes und Farben) oder als CSV-Datei (brand, code, name, hex) hinzu. Muster können dann diese Farben statt der Demo-Farben nutzen.';

  @override
  String get csvMarkOwned => 'Diese Garne habe ich';

  @override
  String get csvMarkOwnedHint =>
      'Ausschalten, um sie nur als Farbliste hinzuzufügen.';

  @override
  String get policyTitle => 'Datenschutzerklärung';

  @override
  String policyDate(Object date) {
    return 'Zuletzt aktualisiert: $date';
  }

  @override
  String get policySummaryTitle => 'Kurz gesagt';

  @override
  String get policySummaryBody =>
      'Kanavella arbeitet auf deinem Gerät. Es gibt kein Konto, keine Werbung, keine Analyse und kein Tracking. Deine Fotos, Muster und andere personenbezogene Daten werden nicht an den Entwickler übermittelt.';

  @override
  String get policyPhotosTitle => 'Fotos';

  @override
  String get policyPhotosBody =>
      'Du wählst jedes Foto über die Systemauswahl; die App hat keinen Zugriff auf den Rest deiner Galerie. Das Foto wird auf dem Gerät umgewandelt. Im Projekt wird nur eine kleine, zugeschnittene Kopie ohne Standortdaten gespeichert. Das ganze Foto bleibt nur erhalten, wenn du diese Option einschaltest.';

  @override
  String get policyStorageTitle => 'Was auf dem Gerät gespeichert wird';

  @override
  String get policyStorageBody =>
      'Projekte, Stichmarkierungen (mit Tag und Reihenfolge), deine Garnliste, Einstellungen und der Status eines Pro-Kaufs. Wenn du ein Projekt löschst, werden seine Daten gelöscht. Das Entfernen der App oder, in der Webversion, das Löschen der Websitedaten löscht alles.';

  @override
  String get policySharingTitle => 'Teilen und Sicherungen';

  @override
  String get policySharingBody =>
      'Bilder, Videos, PDFs und Sicherungsdateien verlassen die App nur, wenn du sie speicherst oder teilst, und gehen nur dorthin, wohin du sie sendest. Ein PDF enthält weder Foto noch Standort oder Notizen. Ein Fortschrittsvideo zeigt nur das Muster und, wenn du sie nicht ausschaltest, Datum und Prozentwert. Unter Android sind die App-Daten von der Google-Cloud-Sicherung ausgenommen. Auf iPhone und iPad können sie je nach Apple-Einstellungen Teil deiner eigenen Gerätesicherung sein.';

  @override
  String get policyPurchaseTitle => 'Käufe';

  @override
  String get policyPurchaseBody =>
      'Pro und Motivpakete werden über Google Play oder den App Store gekauft. Der Store verarbeitet die Zahlung nach seiner eigenen Datenschutzerklärung. Die App erhält nur Produkt, Transaktionsnummer und Status und speichert sie auf dem Gerät. Deine Kartendaten sieht sie nie. Nur dafür nutzt die mobile App eine Netzwerkverbindung.';

  @override
  String get policyWebTitle => 'Webversion';

  @override
  String get policyWebBody =>
      'Fotos und Projekte bleiben im Speicher deines Browsers und werden nicht hochgeladen. Wie bei jeder Website kann der Server, der die App ausliefert, übliche technische Zugriffsprotokolle führen, etwa mit der IP-Adresse.';

  @override
  String get policyRightsTitle => 'Deine Rechte, und Kinder';

  @override
  String get policyRightsBody =>
      'Da der Entwickler keine personenbezogenen Daten über dich besitzt, hast du die volle Kontrolle: Du kannst sie in der App exportieren, ändern oder löschen. Die App richtet sich nicht an Kinder und erhebt von niemandem Daten, auch nicht von Kindern.';

  @override
  String get policyContactTitle => 'Fragen und Änderungen';

  @override
  String get policyContactStore =>
      'Bei Fragen nutze den Entwicklerkontakt auf der Store-Seite der App. Wenn sich diese Erklärung ändert, erscheint die neue Fassung hier mit neuem Datum.';

  @override
  String policyContactMail(Object contact) {
    return 'Fragen: $contact. Wenn sich diese Erklärung ändert, erscheint die neue Fassung hier mit neuem Datum.';
  }

  @override
  String get noneOwnedHint =>
      'Kein Garn in deiner Liste ist als vorhanden markiert. Markiere die Garne, die du hast.';

  @override
  String get sampleProjectName => 'Papagei';

  @override
  String get modeArea => 'Bereich';

  @override
  String get nextCluster => 'Nächste Gruppe';

  @override
  String get fullScreen => 'Vollbild';

  @override
  String get exitFullScreen => 'Vollbild beenden';

  @override
  String workedToday(Object today, Object week) {
    return 'Heute: $today · Letzte 7 Tage: $week';
  }

  @override
  String get timerStart => 'Zeit messen';

  @override
  String timerStop(Object time) {
    return 'Stopp · $time';
  }

  @override
  String get timerHint =>
      'Miss die Zeit, dann wird die Restzeit aus deinem eigenen Tempo berechnet.';

  @override
  String measuredPace(Object count) {
    return 'Dein gemessenes Tempo: $count Stiche pro Stunde';
  }

  @override
  String get keepScreenOn => 'Bildschirm beim Sticken anlassen';

  @override
  String get keepScreenOnHint =>
      'Nur im Tab „Sticken“. Nach 15 Minuten ohne Berührung gilt wieder die normale Einstellung.';

  @override
  String get clearColor => 'Diese Farbe nicht sticken';

  @override
  String clearColorHint(Object count) {
    return '$count Stiche entfallen, dort ist der Stoff zu sehen. Du kannst das rückgängig machen.';
  }

  @override
  String get photoAdjust => 'Foto anpassen';

  @override
  String get adjustBrightness => 'Helligkeit';

  @override
  String get adjustContrast => 'Kontrast';

  @override
  String get adjustSaturation => 'Sättigung';

  @override
  String get adjustHint =>
      'Wirkt nur auf die Musterfarben; dein Foto bleibt unverändert.';

  @override
  String get resetAdjust => 'Zurücksetzen';

  @override
  String get imageTitle => 'Als Bild teilen';

  @override
  String get imageHint =>
      'Zeigt nur das Muster; dein Foto und der Projektname sind nicht im Bild.';

  @override
  String get imageProgress => 'Fortschritt';

  @override
  String get imageSaved => 'Bild gespeichert.';

  @override
  String backupSuggest(Object count, Object name) {
    return 'In „$name“ hast du seit der letzten Sicherung $count Stiche markiert.';
  }

  @override
  String get backupNow => 'Sichern';

  @override
  String get backupLater => 'Später';

  @override
  String get exportCsv => 'CSV exportieren';

  @override
  String get listSaved => 'Liste gespeichert.';

  @override
  String get csvOwnedInFile =>
      'Welche Garne du hast und wie viel davon, wird aus der Datei übernommen.';

  @override
  String get menuBackupAll => 'Alle Projekte sichern';

  @override
  String get backupScreenTitle => 'Sicherung';

  @override
  String get backupAllTitle => 'Alle Projekte in einer Datei';

  @override
  String get backupAllIntro =>
      'Deine Projekte, Markierungen und Garnliste werden in einer Datei gespeichert. Beim Gerätewechsel stellst du die Datei auf dem neuen Gerät wieder her.';

  @override
  String backupAllContents(num projects, num threads) {
    String _temp0 = intl.Intl.pluralLogic(
      projects,
      locale: localeName,
      other: '$projects Projekte',
      one: '1 Projekt',
    );
    String _temp1 = intl.Intl.pluralLogic(
      threads,
      locale: localeName,
      other: '$threads Garne',
      one: '1 Garn',
    );
    return 'Enthält: $_temp0, $_temp1.';
  }

  @override
  String get backupAllPhotos => 'Fotos einschließen';

  @override
  String get backupAllPhotosOn =>
      'Die Fotos sind enthalten; die Datei wird größer.';

  @override
  String get backupAllPhotosOff => 'Die Originalfotos sind nicht enthalten.';

  @override
  String get backupAllRun => 'Alle sichern';

  @override
  String backupAllPreparing(Object done, Object total) {
    return 'Wird vorbereitet: $done / $total';
  }

  @override
  String backupAllSaved(num projects, Object size) {
    String _temp0 = intl.Intl.pluralLogic(
      projects,
      locale: localeName,
      other: '$projects Projekte',
      one: '1 Projekt',
    );
    return 'Sicherung gespeichert: $_temp0, $size.';
  }

  @override
  String backupAllFailed(Object names) {
    return 'Nicht lesbar und daher nicht gesichert: $names';
  }

  @override
  String backupAllPhotosOmitted(Object count) {
    return 'Wegen der Größenbegrenzung ohne Foto gesicherte Projekte: $count';
  }

  @override
  String get backupAllTooLarge =>
      'Deine Projekte passen nicht in eine Datei. Sichere große Projekte einzeln im Tab „Teilen“.';

  @override
  String get backupAllEmpty => 'Es gibt keine Projekte zum Sichern.';

  @override
  String backupSuggestMany(Object count) {
    return 'Du hast seit der letzten Sicherung in $count Projekten viele neue Stiche markiert.';
  }

  @override
  String get restoreIntro =>
      'Wähle die Sicherungsdatei eines Projekts oder aller Projekte. Die Projekte auf diesem Gerät ändern sich nicht.';

  @override
  String restoreSetDate(Object date) {
    return 'Datum der Sicherung: $date';
  }

  @override
  String get restoreSetIntro =>
      'Deine Auswahl wird als neue Projekte hinzugefügt. Die Projekte auf diesem Gerät ändern sich nicht.';

  @override
  String get restoreSelectAll => 'Alle auswählen';

  @override
  String restoreOnDevice(Object progress) {
    return 'Schon auf diesem Gerät ($progress).';
  }

  @override
  String get restoreDamaged =>
      'Die Kopie in der Datei ist beschädigt und kann nicht wiederhergestellt werden.';

  @override
  String get restoreThreads => 'Garnliste';

  @override
  String restoreThreadsNew(Object count) {
    return 'Garne, die in deiner Liste fehlen, werden hinzugefügt: $count. Vorhandene ändern sich nicht.';
  }

  @override
  String get restoreThreadsNone =>
      'Alle diese Garne sind schon in deiner Liste.';

  @override
  String get restoreLimitProjects =>
      'Die kostenlose Version hat ein aktives Projekt; weitere kommen ins Archiv, nichts geht verloren.';

  @override
  String restoreLimitThreads(Object count) {
    return 'Die kostenlose Version speichert bis zu $count Garne; weitere werden nicht hinzugefügt.';
  }

  @override
  String get restoreProFirst =>
      'Wenn du Pro gekauft hast, stelle zuerst deinen Kauf wieder her.';

  @override
  String get restoreRun => 'Auswahl wiederherstellen';

  @override
  String restoreRunning(Object done, Object total) {
    return 'Wird wiederhergestellt: $done / $total';
  }

  @override
  String restoreDone(Object count) {
    return 'Wiederhergestellte Projekte: $count';
  }

  @override
  String restoreDoneArchived(Object count) {
    return 'Wegen der kostenlosen Grenze im Archiv: $count';
  }

  @override
  String restoreDoneThreads(Object count) {
    return 'Hinzugefügte Garne: $count';
  }

  @override
  String restoreThreadsSkipped(Object count) {
    return 'Wegen der kostenlosen Grenze nicht hinzugefügte Garne: $count';
  }

  @override
  String restoreFailed(Object names) {
    return 'Nicht wiederhergestellt: $names';
  }

  @override
  String get parkThread => 'Faden parken';

  @override
  String get parkHint =>
      'Tippe auf den Stich, an dem du weitermachst; der Faden wird dort markiert.';

  @override
  String get parkOnlyOpen => 'Wähle einen Stich, der noch nicht fertig ist.';

  @override
  String get parkOnlyFocus =>
      'Farbfokus ist aktiv: Nur die ausgewählte Farbe kann geparkt werden.';

  @override
  String get parkedThreads => 'Geparkte Fäden';

  @override
  String get parkedHint =>
      'Die Markierung verschwindet, sobald du den Stich markierst.';

  @override
  String get parkRemove => 'Markierung entfernen';

  @override
  String get a11yParked => 'Faden hier geparkt';

  @override
  String showAllCount(Object count) {
    return 'Alle anzeigen ($count)';
  }

  @override
  String get padAdd => 'Rand ergänzen';

  @override
  String get padHint =>
      'Das ganze Foto bleibt; der Rest des Rahmens wird leerer Rand. Zum Platzieren ziehen und zoomen.';

  @override
  String get paddedAreas => 'Ergänzter Rand';

  @override
  String maxHeight(Object unit) {
    return 'Maximale Höhe ($unit)';
  }

  @override
  String get maxHeightHint => 'Leer lassen, um nur die Breite zu begrenzen.';

  @override
  String limitTooSmall(Object count) {
    return 'Das Muster passt nicht in diese Größe: Es braucht mindestens $count Stiche Breite.';
  }

  @override
  String get frameSize => 'Rahmengröße';

  @override
  String get frameSizeHint =>
      'Gib das sichtbare Innenmaß des Rahmens ein. Das Muster wird nicht größer.';

  @override
  String physicalHeight(Object unit) {
    return 'Höhe ($unit)';
  }

  @override
  String get swapSides => 'Breite und Höhe tauschen';

  @override
  String sizeRange(Object min, Object max, Object unit) {
    return 'Gib einen Wert von $min bis $max $unit ein.';
  }

  @override
  String get filmTitle => 'Fortschrittsvideo';

  @override
  String get filmHint =>
      'Deine Stiche erscheinen in der Reihenfolge, in der du sie gestickt hast. Zu sehen ist nur das Muster; dein Foto und der Projektname sind nicht im Video.';

  @override
  String get filmEmpty =>
      'Wenn du Stiche markierst, wird ihre Reihenfolge gespeichert und hier entsteht das Video.';

  @override
  String get filmWatch => 'Video ansehen';

  @override
  String get filmPlay => 'Abspielen';

  @override
  String get filmPause => 'Anhalten';

  @override
  String get filmReplay => 'Noch einmal abspielen';

  @override
  String get filmPosition => 'Stelle im Video';

  @override
  String get filmSquare => 'Quadrat';

  @override
  String get filmTall => 'Hochformat';

  @override
  String filmSeconds(Object count) {
    return '$count Sek.';
  }

  @override
  String filmSample(Object count) {
    return 'Beispiel · $count Sek.';
  }

  @override
  String get filmCaption => 'Datum und Prozentwert anzeigen';

  @override
  String filmPercent(Object percent) {
    return '$percent %';
  }

  @override
  String filmEarlier(Object count) {
    return 'Stiche, deren Reihenfolge nicht bekannt ist, sind von Anfang an zu sehen: $count.';
  }

  @override
  String filmFreeNote(Object count) {
    return 'Hier kannst du jede Länge ansehen. Die kostenlose Version speichert das Beispiel mit $count Sekunden; längere Videos in hoher Auflösung brauchen Pro.';
  }

  @override
  String get filmPreparing => 'Video wird erstellt… Lass die App geöffnet.';

  @override
  String get filmSaved => 'Video gespeichert.';

  @override
  String get filmFailed =>
      'Das Video konnte nicht erstellt werden. Lass die App geöffnet und versuche es noch einmal.';

  @override
  String get filmUnsupported =>
      'Dieser Browser kann keine Videodatei erstellen. Du kannst das Video hier ansehen.';

  @override
  String get paywallReasonVideo =>
      'Längere Fortschrittsvideos in hoher Auflösung brauchen Pro.';

  @override
  String get benefitVideo => 'Fortschrittsvideo bis 60 Sekunden';

  @override
  String get framedTitle => 'Im Rahmen ansehen';

  @override
  String get framedHint =>
      'Das Muster ist fertig gestickt und maßstabsgetreu zu sehen. Dein Foto und der Projektname sind nicht im Bild.';

  @override
  String get framedView => 'Ansicht';

  @override
  String get framedClose => 'Nah';

  @override
  String get framedWall => 'Im Raum';

  @override
  String framedMugScale(String size) {
    return 'Die Tasse daneben ist $size hoch.';
  }

  @override
  String framedSofaScale(String size) {
    return 'Das Sofa darunter ist $size breit.';
  }

  @override
  String get framedAuto => 'Passend zum Muster';

  @override
  String framedInner(String size) {
    return 'Innenmaß: $size';
  }

  @override
  String framedOuter(String size) {
    return 'Außenmaß: $size';
  }

  @override
  String get framedMat => 'Passepartout';

  @override
  String get framedNoMat =>
      'In dieser Größe ist kein Platz für ein Passepartout.';

  @override
  String get framedLightWood => 'Helles Holz';

  @override
  String get framedDarkWood => 'Dunkles Holz';

  @override
  String get framedBlack => 'Schwarz';

  @override
  String get framedWhite => 'Weiß';

  @override
  String get framedWallColor => 'Wand';

  @override
  String get framedWallLight => 'Hell';

  @override
  String get framedWallGreen => 'Grün';

  @override
  String get framedWallDark => 'Dunkel';

  @override
  String get framedFabric => 'Stoff';

  @override
  String get bulkTitle => 'Mehrere hinzufügen';

  @override
  String get bulkHint =>
      'Tippe auf die Farben, die du hast, oder gib ihre Codes ein. Jede Markierung wird sofort gespeichert.';

  @override
  String get bulkCodes => 'Garncodes';

  @override
  String bulkExample(String example) {
    return 'Beispiel: $example';
  }

  @override
  String get bulkMark => 'Codes markieren';

  @override
  String bulkMarked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Garne markiert',
      one: '1 Garn markiert',
      zero: 'Diese Codes sind schon markiert',
    );
    return '$_temp0';
  }

  @override
  String bulkUnmarked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Markierung von $count Garnen entfernt',
      one: 'Markierung von 1 Garn entfernt',
    );
    return '$_temp0';
  }

  @override
  String bulkNotFound(String codes) {
    return 'Nicht in dieser Farbliste: $codes';
  }

  @override
  String get bulkOtherHint =>
      'Demo-Farben sind keine echten Garncodes. Über „Andere Marke“ fügst du die Codes deiner Marke mit ihren Farben hinzu.';

  @override
  String get bulkOtherBrand => 'Andere Marke';

  @override
  String get bulkBrandName => 'Markenname';

  @override
  String bulkPending(int count) {
    return 'Codes ohne Farbe ($count)';
  }

  @override
  String get bulkPendingHint =>
      'Tippe auf einen Code und wähle seine Farbe; erst dann kommt er in deine Liste.';

  @override
  String bulkPickColor(String code) {
    return 'Farbe für $code wählen';
  }

  @override
  String get bulkAll => 'Alle markieren';

  @override
  String get bulkNone => 'Markierungen entfernen';

  @override
  String bulkCount(int owned, int total) {
    return 'Vorhanden: $owned von $total';
  }

  @override
  String get colorHue => 'Farbton';

  @override
  String get colorLightness => 'Helligkeit';

  @override
  String get colorHex => 'Farbcode (#RRGGBB)';

  @override
  String get materialsAllOwned => 'Ich habe alle';

  @override
  String get portraitTitle => 'Porträtvorlage';

  @override
  String portraitActive(String shape) {
    return 'Vorlage: $shape';
  }

  @override
  String get portraitHint =>
      'Nur der Teil des Fotos innerhalb der Form wird gestickt. Darunter kannst du Name und Datum ergänzen.';

  @override
  String get portraitShape => 'Form';

  @override
  String get portraitFull => 'Rechteck';

  @override
  String get portraitOval => 'Oval';

  @override
  String get portraitCircle => 'Kreis';

  @override
  String get portraitHeart => 'Herz';

  @override
  String get portraitArch => 'Bogen';

  @override
  String get portraitName => 'Name (optional)';

  @override
  String get portraitDate => 'Datum oder 2. Zeile (optional)';

  @override
  String get portraitMotif => 'Motiv neben dem Text';

  @override
  String get portraitMotifNone => 'Kein Motiv';

  @override
  String get portraitPaw => 'Pfote';

  @override
  String get portraitFlower => 'Blume';

  @override
  String get portraitStar => 'Stern';

  @override
  String get portraitOutline => 'Linie um die Form';

  @override
  String get portraitInk => 'Farbe von Text, Motiv und Linie';

  @override
  String get portraitInkHint =>
      'Fehlt diese Farbe in den erlaubten Garnen, wird die ähnlichste verwendet.';

  @override
  String get portraitRemove => 'Vorlage entfernen';

  @override
  String get portraitEditText => 'Text der Vorlage ändern';

  @override
  String get portraitCropHint =>
      'Platziere das Foto in der Form: ziehen und zoomen.';

  @override
  String get portraitOutside => 'Außerhalb der Form';

  @override
  String portraitTextTooSmall(int width, int height) {
    return 'Der Text passt nicht in diese Größe. Das Muster braucht mindestens $width × $height Stiche; oder kürze den Text.';
  }

  @override
  String get portraitTextTooLong =>
      'Der Text passt bei diesem Zuschnitt selbst ins größte Muster nicht. Kürze ihn oder wähle einen breiteren Zuschnitt.';

  @override
  String portraitResize(int width, int height) {
    return 'Größe auf $width × $height ändern';
  }

  @override
  String get portraitMotifDropped =>
      'Das Motiv wurde weggelassen, weil es bei dieser Größe nicht neben den Text passt.';

  @override
  String get designsTitle => 'Fertige Motive';

  @override
  String get designsIntro =>
      'Eigens für Kanavella gezeichnete Motive. In jedem Paket ist eines kostenlos, und zu jedem kannst du Namen und Datum hinzufügen.';

  @override
  String packCount(Object count) {
    return 'Motive: $count';
  }

  @override
  String get packOwned => 'Freigeschaltet';

  @override
  String get packUnlock => 'Paket freischalten';

  @override
  String packBuy(Object price) {
    return 'Paket kaufen · $price';
  }

  @override
  String get designFree => 'Kostenlos';

  @override
  String get designLocked => 'Gesperrt';

  @override
  String get designText => 'Name oder Datum hinzufügen (optional)';

  @override
  String get designLine2 => 'Zeile 2';

  @override
  String get designTextTooLong =>
      'Dieses Wort ist zu lang für das Motiv. Kürze es oder teile es mit einem Leerzeichen.';

  @override
  String designMerged(Object count) {
    return 'Deine Farbliste enthält wenige ähnliche Farben. Deshalb wurden Farbtöne zum selben Garn zusammengelegt: $count';
  }

  @override
  String packBenefitDesigns(Object count) {
    return 'Originalmotive: $count, jedes bis 60 × 60 Stiche';
  }

  @override
  String get packBenefitText => 'Namen und Datum unter dem Motiv hinzufügen';

  @override
  String get packBenefitPro =>
      'Funktioniert ohne Pro. Pakete und Pro werden getrennt verkauft; keines enthält das andere.';

  @override
  String get packNoStore =>
      'Im Browser sind keine Käufe möglich. Die kostenlosen Motive kannst du hier nutzen, die anderen ansehen.';

  @override
  String get purchasePackSuccess => 'Paket freigeschaltet. Danke!';

  @override
  String get purchasePackRefunded =>
      'Das Paket wurde nach einer Erstattung gesperrt. Deine Projekte bleiben erhalten.';

  @override
  String get purchaseRestoredSame => 'Deine Käufe sind bereits aktiv.';
}
