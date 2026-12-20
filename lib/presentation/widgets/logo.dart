import 'package:material_ui/material_ui.dart';

/// Çarpı ilmeklerle kurulmuş özgün K harfi.
const List<String> kLogoK = ['#...#', '#..#.', '#.#..', '##...', '#.#..', '#..#.', '#...#'];

class KLogo extends StatelessWidget {
  const KLogo({super.key, this.size = 40, this.color = const Color(0xFFA64D69), this.background = const Color(0xFFEAA5B5)});
  final double size;
  final Color color;
  final Color background;

  @override
  // Süs: yanındaki başlık metni uygulama adını zaten okur; ekran okuyucu iki kez söylemesin.
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _LogoPainter(color, background)),
    ),
  );
}

class _LogoPainter extends CustomPainter {
  _LogoPainter(this.color, this.background);
  final Color color;
  final Color background;

  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(size.width * 0.22));
    canvas.drawRRect(r, Paint()..color = background);
    const cols = 5, rows = 7;
    final cell = size.width * 0.78 / rows;
    final ox = (size.width - cols * cell) / 2, oy = (size.height - rows * cell) / 2;
    final p = Paint()
      ..color = color
      ..strokeWidth = cell * 0.28
      ..strokeCap = StrokeCap.round;
    for (var y = 0; y < rows; y++) {
      for (var x = 0; x < cols; x++) {
        if (kLogoK[y][x] != '#') continue;
        final l = ox + x * cell + cell * 0.2, t = oy + y * cell + cell * 0.2;
        final rr = ox + (x + 1) * cell - cell * 0.2, b = oy + (y + 1) * cell - cell * 0.2;
        canvas.drawLine(Offset(l, t), Offset(rr, b), p);
        canvas.drawLine(Offset(l, b), Offset(rr, t), p);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LogoPainter old) => old.color != color || old.background != background;
}
