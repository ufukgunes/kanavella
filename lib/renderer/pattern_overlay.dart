part of 'pattern_view.dart';

/// Cetvel şeritlerinin kalınlığı: satır numarasının basamak sayısına göre.
EdgeInsets _rulerInsets(double font, int rows) => EdgeInsets.only(left: math.max(2, '$rows'.length) * font * 0.62 + 8, top: font + 8);

/// Cetvel numaraları her karede yeniden dizilmesin diye saklanır.
class _RulerLabels {
  final Map<(int, bool), TextPainter> _cache = {};
  Object? _style;

  TextPainter of(int n, {required bool strong, required double font, required Color color, required Color strongColor}) {
    final style = (font, color, strongColor);
    if (style != _style) {
      dispose();
      _style = style;
    }
    return _cache.putIfAbsent(
      (n, strong),
      () => TextPainter(
        text: TextSpan(
          text: '$n',
          style: TextStyle(
            fontFamily: 'NotoSans',
            fontSize: font,
            height: 1,
            fontWeight: strong ? FontWeight.w700 : FontWeight.w400,
            color: strong ? strongColor : color,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(),
    );
  }

  void dispose() {
    for (final t in _cache.values) {
      t.dispose();
    }
    _cache.clear();
  }
}

/// Numaralar üst üste binmeyecek en sık aralık.
int rulerStep(double scale, double minSpacing) {
  for (final step in const [1, 5, 10, 20, 50, 100]) {
    if (step * scale >= minSpacing) return step;
  }
  return 200;
}

/// Desenin üstündeki sabit katman: satır/sütun numaraları ve seçilen alan.
class _OverlayPainter extends CustomPainter {
  _OverlayPainter({
    required this.viewport,
    required this.selection,
    required this.labels,
    required this.rulers,
    required this.font,
    required this.cursor,
    required this.background,
    required this.text,
    required this.accent,
    required this.onAccent,
  }) : super(repaint: Listenable.merge([viewport, selection]));

  final PatternViewport viewport;
  final ValueNotifier<(int, int)?> selection;
  final _RulerLabels labels;
  final EdgeInsets rulers;
  final double font;
  final int? cursor;
  final Color background;
  final Color text;
  final Color accent;
  final Color onAccent;

  @override
  void paint(Canvas canvas, Size size) {
    if (!viewport.ready) return;
    _paintSelection(canvas, size);
    if (rulers != EdgeInsets.zero) _paintRulers(canvas, size);
  }

  void _paintSelection(Canvas canvas, Size size) {
    final sel = selection.value;
    if (sel == null) return;
    final cols = viewport.cols, s = viewport.scale, o = viewport.offset;
    final x0 = math.min(sel.$1 % cols, sel.$2 % cols), x1 = math.max(sel.$1 % cols, sel.$2 % cols);
    final y0 = math.min(sel.$1 ~/ cols, sel.$2 ~/ cols), y1 = math.max(sel.$1 ~/ cols, sel.$2 ~/ cols);
    final r = Rect.fromLTRB(o.dx + x0 * s, o.dy + y0 * s, o.dx + (x1 + 1) * s, o.dy + (y1 + 1) * s);
    canvas.drawRect(r, Paint()..color = accent.withValues(alpha: 0.18));
    canvas.drawRect(
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = accent,
    );
    final t = TextPainter(
      text: TextSpan(
        text: '${x1 - x0 + 1} × ${y1 - y0 + 1}',
        style: TextStyle(fontFamily: 'NotoSans', fontSize: font + 4, height: 1, fontWeight: FontWeight.w700, color: onAccent),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    // Parmağın altında kalmasın: seçimin üstünde, yer yoksa içinde.
    final w = t.width + 14, h = t.height + 10;
    final left = clampSpan(r.center.dx - w / 2, rulers.left + 2, size.width - w - 2);
    final top = clampSpan(r.top - h - 6, rulers.top + 2, size.height - h - 2);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(left, top, w, h), const Radius.circular(6)), Paint()..color = accent);
    t.paint(canvas, Offset(left + 7, top + 5));
    t.dispose();
  }

  void _paintRulers(Canvas canvas, Size size) {
    final cols = viewport.cols, rows = viewport.rows, s = viewport.scale, o = viewport.offset;
    final left = rulers.left, top = rulers.top;
    final bg = Paint()..color = background;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, top), bg);
    canvas.drawRect(Rect.fromLTWH(0, top, left, size.height - top), bg);
    final cx = cursor == null || cursor! >= cols * rows ? null : cursor! % cols;
    final cy = cx == null ? null : cursor! ~/ cols;
    final tick = Paint()
      ..color = text.withValues(alpha: 0.45)
      ..strokeWidth = 1;

    void axis({required int count, required double origin, required double from, required double to, required int? current, required bool horizontal}) {
      // Satır numaraları alt alta, sütun numaraları yan yana dizilir: gereken en az aralık farklı.
      final step = rulerStep(s, horizontal ? '$count'.length * font * 0.62 + 8 : font + 6);
      final first = math.max(0, ((from - origin) / s).floor()), last = math.min(count - 1, ((to - origin) / s).floor());
      canvas.save();
      canvas.clipRect(horizontal ? Rect.fromLTRB(from, 0, to, top) : Rect.fromLTRB(0, from, left, to));
      final cur = current == null ? null : origin + (current + 0.5) * s;
      for (var n = first; n <= last; n++) {
        if (n > 0 && n % 10 == 0) {
          final p = origin + n * s;
          canvas.drawLine(horizontal ? Offset(p, top - 4) : Offset(left - 4, p), horizontal ? Offset(p, top) : Offset(left, p), tick);
        }
        if ((n + 1) % step != 0 || n == current) continue;
        final t = labels.of(n + 1, strong: false, font: font, color: text, strongColor: onAccent);
        final p = origin + (n + 0.5) * s;
        // Şeridin ucunda yarım kalan numara yazılmaz ("19" yerine "9" gibi okunabilir).
        final half = (horizontal ? t.width : t.height) / 2;
        if (p - half < from || p + half > to) continue;
        // İmleç numarasına değecek etiket atlanır.
        if (cur != null && (p - cur).abs() < (horizontal ? t.width + 10 : t.height + 5)) continue;
        t.paint(canvas, horizontal ? Offset(p - t.width / 2, (top - t.height) / 2) : Offset(left - t.width - 5, p - t.height / 2));
      }
      if (cur != null && current! >= first && current <= last) {
        final t = labels.of(current + 1, strong: true, font: font, color: text, strongColor: onAccent);
        final box = horizontal
            ? Rect.fromCenter(center: Offset(cur, top / 2), width: math.max(s, t.width + 6), height: top)
            : Rect.fromCenter(center: Offset(left / 2, cur), width: left, height: math.max(s, t.height + 4));
        canvas.drawRect(box, Paint()..color = accent);
        t.paint(canvas, Offset(horizontal ? cur - t.width / 2 : left - t.width - 5, (horizontal ? top / 2 : cur) - t.height / 2));
      }
      canvas.restore();
    }

    axis(count: cols, origin: o.dx, from: left, to: size.width, current: cx, horizontal: true);
    axis(count: rows, origin: o.dy, from: top, to: size.height, current: cy, horizontal: false);
    final edge = Paint()
      ..color = text.withValues(alpha: 0.35)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(left, top), Offset(size.width, top), edge);
    canvas.drawLine(Offset(left, top), Offset(left, size.height), edge);
  }

  @override
  bool shouldRepaint(covariant _OverlayPainter old) =>
      old.cursor != cursor ||
      old.rulers != rulers ||
      old.font != font ||
      old.background != background ||
      old.text != text ||
      old.accent != accent ||
      old.onAccent != onAccent ||
      old.viewport != viewport;
}
