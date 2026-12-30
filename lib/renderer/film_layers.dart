part of 'pattern_view.dart';

/// İlerleme videosunun iki ucu: boş kumaş ve bütün ilmekleri işlenmiş desen (RGBA). Aradaki kareleri [FilmCanvas] kurar.
/// Kaynak fotoğrafı, proje adı veya başka bir bilgi içermez.
Future<({Uint8List empty, Uint8List full})> renderFilmLayers(PatternPaintData data, FilmLayout layout) async {
  final g = data.grid;
  if (!layout.stitches) {
    // Hücre birkaç pikselse çarpı seçilmez; düz renk, pikselleri bölüştürmeden doğrudan yazılır.
    int pixel(int rgb) => 0xFF000000 | (rgb & 0xFF) << 16 | (rgb & 0xFF00) | (rgb >> 16) & 0xFF;
    final empty = Uint32List(layout.width * layout.height)..fillRange(0, layout.width * layout.height, pixel(kFabricLight.toARGB32() & 0xFFFFFF));
    final full = Uint32List.fromList(empty);
    for (var i = 0; i < g.length; i++) {
      final c = g.cells[i];
      if (c == kEmptyCell || c >= data.colors.length) continue;
      final r = layout.rectOf(i);
      for (var y = r.top; y < r.bottom; y++) {
        full.fillRange(y * layout.width + r.left, y * layout.width + r.right, pixel(data.colors[c]));
      }
    }
    return (empty: Uint8List.sublistView(empty), full: Uint8List.sublistView(full));
  }

  final size = Size(layout.width.toDouble(), layout.height.toDouble());
  final vp = PatternViewport()
    ..cols = g.width
    ..rows = g.height
    ..scale = layout.cell
    ..size = size
    ..offset = Offset(layout.origin.$1, layout.origin.$2);
  final atlas = await _PatternViewState._buildAtlas(const []);
  Future<Uint8List> draw(PatternGrid grid) => _pixels(size, (canvas) {
    _PatternPainter(
      data: PatternPaintData(grid: grid, colors: data.colors, symbols: const [], gridVersion: 0),
      viewport: vp,
      mode: PatternViewMode.fabric,
      darkFabric: false,
      colorImage: null,
      photoImage: null,
      overlayImage: null,
      atlas: atlas,
      workBg: kFabricLight,
      export: true,
    ).paint(canvas, size);
  });
  try {
    return (empty: await draw(PatternGrid(g.width, g.height)), full: await draw(g));
  } finally {
    atlas.dispose();
    vp.dispose();
  }
}

/// Videonun yazı şeridi: ortada tek satır, sığmazsa küçülür.
Future<Uint8List> renderFilmCaption(FilmLayout layout, String text) {
  final r = layout.caption;
  final size = Size((r.right - r.left).toDouble(), (r.bottom - r.top).toDouble());
  return _pixels(size, (canvas) {
    canvas.drawRect(Offset.zero & size, Paint()..color = kFabricLight);
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(fontFamily: 'NotoSans', fontSize: size.height * 0.44, height: 1, color: const Color(0xFF493B3B)),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final k = math.min(1.0, size.width * 0.9 / tp.width);
    canvas
      ..translate(size.width / 2, size.height * 0.6)
      ..scale(k);
    tp
      ..paint(canvas, Offset(-tp.width / 2, -tp.height / 2))
      ..dispose();
  });
}

Future<Uint8List> _pixels(Size size, void Function(Canvas canvas) paint) async {
  final rec = ui.PictureRecorder();
  paint(Canvas(rec));
  final picture = rec.endRecording();
  final image = await picture.toImage(size.width.round(), size.height.round());
  picture.dispose();
  final data = await image.toByteData();
  image.dispose();
  if (data == null) throw StateError('Görsel üretilemedi');
  return Uint8List.sublistView(data);
}
