import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../domain/focus_region.dart';
import '../../domain/grid.dart';
import '../../renderer/pattern_view.dart' show kFabricLight;

/// Grid'in renkli küçük önizlemesi (1 piksel = 1 hücre, keskin büyütme).
class GridPreview extends StatefulWidget {
  const GridPreview({super.key, required this.grid, required this.colors, this.source, this.background = kFabricLight, this.focus});
  final PatternGrid grid;
  final List<int> colors;

  /// Verilirse korunan odak bölgesi çerçeveyle gösterilir.
  final FocusRegion? focus;

  /// Verilirse hücre örnekleri (fotoğraf görünümü) çizilir.
  final Uint8List? source;

  /// Boş hücrelerin rengi. Kumaş tonu, boş kenarlı desenin sınırını beyaz kartta da gösterir.
  final Color background;

  @override
  State<GridPreview> createState() => _GridPreviewState();
}

class _GridPreviewState extends State<GridPreview> {
  ui.Image? _img;
  Object? _key;

  @override
  void initState() {
    super.initState();
    _build();
  }

  @override
  void didUpdateWidget(covariant GridPreview old) {
    super.didUpdateWidget(old);
    _build();
  }

  void _build() {
    final k = Object.hash(identityHashCode(widget.grid), Object.hashAll(widget.colors), identityHashCode(widget.source));
    if (k == _key) return;
    _key = k;
    final g = widget.grid;
    final px = Uint8List(g.length * 4);
    for (var i = 0; i < g.length; i++) {
      final c = g.cells[i];
      if (c == kEmptyCell) continue;
      int r, gg, b;
      final src = widget.source;
      if (src != null && src.length == g.length * 3) {
        r = src[i * 3];
        gg = src[i * 3 + 1];
        b = src[i * 3 + 2];
      } else {
        if (c >= widget.colors.length) continue;
        final rgb = widget.colors[c];
        r = (rgb >> 16) & 0xFF;
        gg = (rgb >> 8) & 0xFF;
        b = rgb & 0xFF;
      }
      px[i * 4] = r;
      px[i * 4 + 1] = gg;
      px[i * 4 + 2] = b;
      px[i * 4 + 3] = 255;
    }
    final c = Completer<ui.Image>();
    ui.decodeImageFromPixels(px, g.width, g.height, ui.PixelFormat.rgba8888, c.complete);
    c.future.then((img) {
      if (!mounted || _key != k) return img.dispose();
      setState(() {
        _img?.dispose();
        _img = img;
      });
    });
  }

  @override
  void dispose() {
    _img?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Yeni resim bir kare sonra gelir; o arada eski resim yeni desenin oranına esnemez.
    final g = widget.grid, i = _img;
    return AspectRatio(
      aspectRatio: i == null ? g.width / g.height : i.width / i.height,
      child: CustomPaint(painter: _PreviewPainter(_img, widget.background, widget.focus)),
    );
  }
}

class _PreviewPainter extends CustomPainter {
  _PreviewPainter(this.img, this.bg, this.focus);
  final ui.Image? img;
  final Color bg;
  final FocusRegion? focus;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = bg);
    final i = img;
    if (i == null) return;
    canvas.drawImageRect(i, Rect.fromLTWH(0, 0, i.width.toDouble(), i.height.toDouble()), Offset.zero & size, Paint()..filterQuality = FilterQuality.none);
    final f = focus;
    if (f != null) paintFocusFrame(canvas, Rect.fromLTWH(f.left * size.width, f.top * size.height, f.width * size.width, f.height * size.height));
  }

  @override
  bool shouldRepaint(covariant _PreviewPainter old) => old.img != img || old.bg != bg || old.focus != focus;
}

/// Odak bölgesi çerçevesi: her zeminde görünsün diye koyu dış + açık iç çizgi ve köşe imleri.
void paintFocusFrame(Canvas canvas, Rect r) {
  canvas.drawRect(
    r,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = const Color(0xCC000000),
  );
  canvas.drawRect(
    r,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = const Color(0xFFFFFFFF),
  );
  final k = (r.shortestSide * 0.25).clamp(4.0, 18.0);
  final corner = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3
    ..strokeCap = StrokeCap.square
    ..color = const Color(0xFFEAA5B5);
  for (final (p, dx, dy) in [(r.topLeft, 1.0, 1.0), (r.topRight, -1.0, 1.0), (r.bottomLeft, 1.0, -1.0), (r.bottomRight, -1.0, -1.0)]) {
    canvas.drawLine(p, p + Offset(k * dx, 0), corner);
    canvas.drawLine(p, p + Offset(0, k * dy), corner);
  }
}
