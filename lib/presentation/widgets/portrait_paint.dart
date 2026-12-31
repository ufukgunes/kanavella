import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../domain/fabric.dart' show otherAxis;
import '../../domain/portrait.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../pattern_engine/portrait.dart';

String portraitShapeName(AppLocalizations l, PortraitShape s) => switch (s) {
  PortraitShape.full => l.portraitFull,
  PortraitShape.oval => l.portraitOval,
  PortraitShape.circle => l.portraitCircle,
  PortraitShape.heart => l.portraitHeart,
  PortraitShape.arch => l.portraitArch,
};

/// Şablonun kadraj üzerindeki çizimi: biçimin dışı zemin rengiyle örtülür, yazı altındaki şeride gelir.
///
/// Yazı ilmek ilmek, yazının sığdığı en küçük desen boyutuna göre çizilir; kesin görünüm kurulum ekranındadır.
class PortraitOverlay {
  PortraitOverlay(this.template, this.aspect) : _layout = _nominal(template, aspect);

  final PortraitTemplate template;
  final double aspect;
  final PortraitLayout _layout;

  static PortraitLayout _nominal(PortraitTemplate t, double aspect) {
    int width(int longSide) => aspect >= 1 ? longSide : math.max(1, (longSide * aspect).round());
    final w = PortraitText(t).widthFor(aspect: aspect, from: width(60), max: width(500)) ?? width(60);
    return layoutPortrait(t, w, otherAxis(w, aspect));
  }

  /// Biçimi çevreleyen kutu: fotoğraf en az burayı kaplar.
  Rect shapeRect(Rect frame) {
    final b = template.box(aspect);
    return Rect.fromLTWH(frame.left + b.left * frame.width, frame.top + b.top * frame.height, b.width * frame.width, b.height * frame.height);
  }

  Path shapePath(Rect frame) {
    final r = shapeRect(frame);
    return Path()..addPolygon([for (final (x, y) in portraitOutlines[template.shape]!) Offset(r.left + x * r.width, r.top + y * r.height)], true);
  }

  void paint(Canvas canvas, Rect frame, Color ground) {
    final shape = shapePath(frame);
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(frame)
        ..addPath(shape, Offset.zero),
      Paint()..color = ground,
    );
    final ink = Color(0xFF000000 | template.ink);
    final cell = frame.width / _layout.cols;
    if (template.outline) {
      canvas
        ..save()
        ..clipPath(shape)
        ..drawPath(
          shape,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2 * cell
            ..color = ink,
        )
        ..restore();
    }
    final paint = Paint()..color = ink;
    final ch = frame.height / _layout.rows;
    for (var y = _layout.bandTop; y < _layout.rows; y++) {
      for (var x = 0; x < _layout.cols; x++) {
        if (!_layout.ink[y * _layout.cols + x]) continue;
        final from = x;
        while (x + 1 < _layout.cols && _layout.ink[y * _layout.cols + x + 1]) {
          x++;
        }
        // Küçük bindirme, komşu satırlar arasında kılcal çizgi kalmasın diye.
        canvas.drawRect(Rect.fromLTRB(frame.left + from * cell, frame.top + y * ch, frame.left + (x + 1) * cell, frame.top + (y + 1) * ch + 0.4), paint);
      }
    }
  }
}

/// Biçim seçeneğinin küçük simgesi.
class PortraitShapeIcon extends StatelessWidget {
  const PortraitShapeIcon(this.shape, {super.key, this.size = 18});
  final PortraitShape shape;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _ShapeIconPainter(shape, IconTheme.of(context).color ?? Theme.of(context).colorScheme.onSurface));
}

class _ShapeIconPainter extends CustomPainter {
  _ShapeIconPainter(this.shape, this.color);
  final PortraitShape shape;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final frame = (Offset.zero & size).deflate(1);
    canvas.drawPath(
      PortraitOverlay(PortraitTemplate(shape: shape), 1).shapePath(shape == PortraitShape.full ? frame.deflate(1.5) : frame),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _ShapeIconPainter old) => old.shape != shape || old.color != color;
}

/// Şablon ekranındaki örnek: fotoğraf (varsa) biçimin içine ortalanır.
class PortraitPreview extends StatelessWidget {
  const PortraitPreview({super.key, required this.overlay, required this.ground, this.image});
  final PortraitOverlay overlay;
  final Color ground;
  final ui.Image? image;

  @override
  Widget build(BuildContext context) => Center(
    child: AspectRatio(
      aspectRatio: overlay.aspect,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: CustomPaint(size: Size.infinite, painter: _PreviewPainter(overlay, ground, image)),
      ),
    ),
  );
}

class _PreviewPainter extends CustomPainter {
  _PreviewPainter(this.overlay, this.ground, this.image);
  final PortraitOverlay overlay;
  final Color ground;
  final ui.Image? image;

  @override
  void paint(Canvas canvas, Size size) {
    final frame = Offset.zero & size;
    final r = overlay.shapeRect(frame);
    final img = image;
    canvas.drawRect(frame, Paint()..color = const Color(0xFFC9BDB6));
    if (img != null) {
      final full = Size(img.width.toDouble(), img.height.toDouble());
      final src = applyBoxFit(BoxFit.cover, full, r.size).source;
      canvas.drawImageRect(img, Alignment.center.inscribe(src, Offset.zero & full), r, Paint()..filterQuality = FilterQuality.medium);
    }
    overlay.paint(canvas, frame, ground);
  }

  @override
  bool shouldRepaint(covariant _PreviewPainter old) => old.overlay != overlay || old.ground != ground || old.image != image;
}
