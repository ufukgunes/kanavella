import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_controller.dart';
import '../../app/scope.dart';
import '../../catalog/demo_names.dart' as names;
import '../../domain/fabric.dart';
import '../../domain/thread.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../pattern_engine/image_input.dart';
import '../../storage/backup.dart';

/// Genişlik eşiği: tablette ve geniş web'de ayarlar solda, desen sağda.
bool isWide(BuildContext context) => MediaQuery.sizeOf(context).width >= 900;

/// Klavye kısayolu ipucu yalnız klavye olması muhtemel yerlerde gösterilir: web, masaüstü
/// ve geniş ekran (klavyeli tablet). Dokunmatik telefonda yer kaplamaz, ekran okuyucuda okunmaz.
bool showKeyboardHint(BuildContext context) {
  if (kIsWeb) return true;
  final p = defaultTargetPlatform;
  if (p != TargetPlatform.android && p != TargetPlatform.iOS) return true;
  return isWide(context);
}

void showSnack(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

/// Penceredeki yazı kutularının denetleyicilerini, pencere kapanma canlandırması bitip kalkınca bırakır.
/// Pencere sonucu döner dönmez bırakılırsa hâlâ çizilen kutu hata verir.
class DisposeWithDialog extends StatefulWidget {
  const DisposeWithDialog({super.key, required this.controllers, required this.child});
  final List<TextEditingController> controllers;
  final Widget child;

  @override
  State<DisposeWithDialog> createState() => _DisposeWithDialogState();
}

class _DisposeWithDialogState extends State<DisposeWithDialog> {
  @override
  void dispose() {
    for (final c in widget.controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Geri alma düğmeli bildirim. Eylemli bildirim varsayılan olarak kalıcıdır ve sonraki ekranların üstünü örter;
/// burada kendiliğinden kapanır (geri alma ayrıca başlık çubuğunda durur).
void showUndoSnack(BuildContext context, String text, VoidCallback onUndo) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(text),
        persist: false,
        duration: const Duration(seconds: 6),
        action: SnackBarAction(label: context.l.undo, onPressed: onUndo),
      ),
    );
}

String fmtNum(BuildContext context, num v, {int decimals = 0}) {
  final f = NumberFormat.decimalPatternDigits(locale: Localizations.localeOf(context).toString(), decimalDigits: decimals);
  return f.format(v);
}

/// Yazı kutusuna konacak sayı: yerel ondalık işareti; gereksiz sıfır ve binlik ayırıcı yok.
String fmtInput(BuildContext context, num v, {int decimals = 2}) {
  final f = NumberFormat.decimalPattern(Localizations.localeOf(context).toString())
    ..turnOffGrouping()
    ..maximumFractionDigits = decimals;
  return f.format(v);
}

/// İlerleme yüzdesi her ekranda aynı: aşağı yuvarlanır (bitmeden %100 görünmez),
/// ondalık yalnız gerekiyorsa gösterilir (0, 12,3, 100).
String progressLabel(BuildContext context, double fraction) {
  final tenths = (fraction * 1000 + 1e-9).floor().clamp(0, 1000);
  return AppLocalizations.of(context).progressPercent(fmtNum(context, tenths / 10, decimals: tenths % 10 == 0 ? 0 : 1));
}

String fmtDate(BuildContext context, DateTime d) => DateFormat.yMMMd(Localizations.localeOf(context).toString()).add_Hm().format(d.toLocal());

/// Dosya boyutu: 1 MB'nin altında KB, üstünde bir ondalıkla MB.
String fmtFileSize(BuildContext context, int bytes) {
  const mb = 1024 * 1024;
  return bytes < mb ? '${fmtNum(context, (bytes / 1024).ceil())} KB' : '${fmtNum(context, bytes / mb, decimals: 1)} MB';
}

String unitLabel(AppLocalizations l, LengthUnit u) => u == LengthUnit.cm ? l.unitCm : l.unitInch;

String fmtLen(BuildContext context, double cm, LengthUnit u) => fmtNum(context, FabricCalc.toUnit(cm, u), decimals: 2);

class ColorBox extends StatelessWidget {
  const ColorBox({super.key, required this.rgb, this.size = 24, this.symbol});
  final int rgb;
  final double size;
  final String? symbol;

  @override
  Widget build(BuildContext context) {
    final r = (rgb >> 16) & 0xFF, g = (rgb >> 8) & 0xFF, b = rgb & 0xFF;
    final light = 0.299 * r + 0.587 * g + 0.114 * b > 150;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Color(0xFF000000 | rgb),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0x55000000)),
      ),
      child: symbol == null
          ? null
          : Text(
              symbol!,
              style: TextStyle(
                fontFamily: 'NotoSans',
                fontWeight: FontWeight.w700,
                fontSize: size * (symbol!.runes.length > 1 ? 0.42 : 0.6),
                color: light ? const Color(0xFF111111) : Colors.white,
                height: 1,
              ),
            ),
    );
  }
}

class InfoRow extends StatelessWidget {
  const InfoRow(this.label, this.value, {super.key});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(label, style: Theme.of(context).textTheme.bodyMedium)),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}

class NoticeBox extends StatelessWidget {
  const NoticeBox({super.key, required this.text, this.icon, this.warning = false});
  final String text;

  /// Verilmezse uyarıda üçgen, bilgide "i": uyarı yalnız renkle ayırt edilmez.
  final IconData? icon;
  final bool warning;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fg = warning ? cs.onErrorContainer : cs.onSurface;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: warning ? cs.errorContainer : cs.surfaceContainerHighest, borderRadius: BorderRadius.circular(12)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon ?? (warning ? Icons.warning_amber_rounded : Icons.info_outline), size: 20, color: fg),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: TextStyle(color: fg)),
          ),
        ],
      ),
    );
  }
}

String demoLabel(ThreadColor t) => t.isDemo ? '${t.code} · DEMO' : '${t.brand} ${t.code}';

extension ThreadNameX on BuildContext {
  /// Demo renklerinde arayüz dilindeki ad; kullanıcının ipliklerinde kendi adı.
  String threadName(ThreadColor t) => names.threadName(t, Localizations.localeOf(this).languageCode);
}

String imageErrorText(AppLocalizations l, Object e) {
  if (e is ImageInputException) {
    return switch (e.error) {
      ImageInputError.unsupportedFormat => l.imageUnsupported,
      ImageInputError.tooLarge => l.imageTooLarge(e.detail ?? ''),
      ImageInputError.corrupt => l.imageCorrupt,
    };
  }
  return l.errorGeneric('$e');
}

String backupErrorText(AppLocalizations l, Object e) {
  if (e is BackupException) {
    final m = switch (e.error) {
      BackupError.tooLarge => l.backupErrTooLarge,
      BackupError.notArchive => l.backupErrNotArchive,
      BackupError.missingManifest => l.backupErrManifest,
      BackupError.unsupportedVersion => l.backupErrVersion,
      BackupError.invalidPath => l.backupErrPath,
      BackupError.integrity => l.backupErrIntegrity,
      BackupError.invalidGrid => l.backupErrGrid,
      BackupError.invalidData => l.backupErrData,
    };
    return '$m ${l.backupUnchanged}';
  }
  return '${l.errorGeneric('$e')} ${l.backupUnchanged}';
}

String purchaseNoticeText(AppLocalizations l, PurchaseNotice n) => switch (n) {
  PurchaseNotice.success => l.purchaseSuccess,
  PurchaseNotice.packSuccess => l.purchasePackSuccess,
  PurchaseNotice.pending => l.purchasePending,
  PurchaseNotice.failed => l.purchaseFailed,
  PurchaseNotice.cancelled => l.purchaseCancelled,
  PurchaseNotice.refunded => l.purchaseRefunded,
  PurchaseNotice.packRefunded => l.purchasePackRefunded,
  PurchaseNotice.restoredNone => l.purchaseRestoredNone,
  PurchaseNotice.restoredSame => l.purchaseRestoredSame,
  PurchaseNotice.unavailable => l.purchaseUnavailable,
  PurchaseNotice.notConfigured => l.purchaseNotConfigured,
};

/// Satın alma bildirimlerini snackbar olarak gösterir.
class PurchaseNoticeListener extends StatefulWidget {
  const PurchaseNoticeListener({super.key, required this.child});
  final Widget child;
  @override
  State<PurchaseNoticeListener> createState() => _PurchaseNoticeListenerState();
}

class _PurchaseNoticeListenerState extends State<PurchaseNoticeListener> {
  AppController? _app;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final app = AppScope.read(context);
    if (_app != app) {
      _app?.purchaseNotice.removeListener(_on);
      _app = app..purchaseNotice.addListener(_on);
    }
  }

  void _on() {
    final n = _app?.purchaseNotice.value;
    if (n == null || !mounted) return;
    showSnack(context, purchaseNoticeText(context.l, n));
    // Aynı turda diğer dinleyiciler (açık ödeme ekranı) de değeri görsün.
    final app = _app;
    scheduleMicrotask(() {
      if (app?.purchaseNotice.value == n) app?.purchaseNotice.value = null;
    });
  }

  @override
  void dispose() {
    _app?.purchaseNotice.removeListener(_on);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class LabeledSlider extends StatelessWidget {
  const LabeledSlider({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.divisions,
    this.display,
    this.onChangeEnd,
  });
  final String label;
  final double value;
  final double min;
  final double max;
  final int? divisions;
  final String? display;
  final ValueChanged<double> onChanged;
  final ValueChanged<double>? onChangeEnd;

  @override
  Widget build(BuildContext context) {
    final shown = display ?? value.round().toString();
    // Ekran okuyucu tek öğe okur: ad + gerçek değer ("Renk sayısı, 12"), aralığın yüzdesi değil.
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(label)),
              ExcludeSemantics(
                child: Text(shown, style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          // Çok adımlı sürgüde adım çizgileri tek bir kalın çizgiye dönüşür; gösterilmez.
          SliderTheme(
            data: SliderTheme.of(context).copyWith(tickMarkShape: (divisions ?? 0) > 60 ? SliderTickMarkShape.noTickMark : null),
            child: Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              divisions: divisions,
              label: shown,
              semanticFormatterCallback: (v) => (v - value).abs() < 1e-9 ? shown : v.round().toString(),
              onChanged: onChanged,
              onChangeEnd: onChangeEnd,
            ),
          ),
        ],
      ),
    );
  }
}

/// Dar bölmede kelimeyi ortasından bölmek yerine sığana kadar küçülten tek satırlık etiket.
class OneLineLabel extends StatelessWidget {
  const OneLineLabel(this.text, {super.key, this.scale = 1});
  final String text;

  /// Yazı oranı; aynı satırdaki etiketler için [evenScale] ile bulunur.
  final double scale;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(
      text,
      maxLines: 1,
      softWrap: false,
      style: scale == 1 ? null : TextStyle(fontSize: (DefaultTextStyle.of(context).style.fontSize ?? 14) * scale),
    ),
  );

  /// Simgeli, eşit genişlikte [labels] seçicisinde hepsine uyan ortak yazı oranı. Yalnız uzun olan
  /// küçülürse aynı satırda farklı boyda yazılar oluşur.
  static double evenScale(BuildContext context, double width, List<String> labels) {
    final style = Theme.of(context).textTheme.labelLarge;
    final scaler = MediaQuery.textScalerOf(context);
    var widest = 1.0;
    for (final s in labels) {
      final t = TextPainter(
        text: TextSpan(text: s, style: style),
        textDirection: Directionality.of(context),
        textScaler: scaler,
      )..layout();
      widest = math.max(widest, t.width);
      t.dispose();
    }
    const around = 56.0; // simge, aralık, iç boşluk ve kenar çizgisi
    return ((width / labels.length - around) / widest).clamp(0.3, 1.0);
  }
}
