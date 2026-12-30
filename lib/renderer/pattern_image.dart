part of 'pattern_view.dart';

/// Paylaşılabilir görselin türü.
enum PatternImageKind { stitched, hoop, progress }

/// Desenin PNG görseli: işlenmiş görünüm, kasnakta ya da şu ana kadar işlenen kısım.
/// Kaynak fotoğrafı, proje adı veya başka bir bilgi içermez.
Future<Uint8List> renderPatternImage(PatternPaintData data, PatternImageKind kind, {bool darkFabric = false, double longSide = 2048}) async {
  final g = data.grid;
  final hoop = kind == PatternImageKind.hoop;
  final vp = PatternViewport()
    ..cols = g.width
    ..rows = g.height;
  final Size size;
  if (hoop) {
    final cells = _diagonal(g.width, g.height) + 2 * _hoopMargin + 3.2;
    vp.scale = clampSpan(longSide / cells, 3, 24);
    final side = cells * vp.scale + 14 + vp.scale;
    size = Size(side, side);
  } else {
    const margin = 2; // kenarda boş kumaş (hücre)
    vp.scale = clampSpan(longSide / (math.max(g.width, g.height) + 2 * margin), 4, 24).floorToDouble();
    size = Size((g.width + 2 * margin) * vp.scale, (g.height + 2 * margin) * vp.scale);
  }
  vp
    ..size = size
    ..offset = Offset((size.width - g.width * vp.scale) / 2, (size.height - g.height * vp.scale) / 2);

  final colors = await _PatternViewState._buildImage(_PatternViewState._colorPixels(data), g.width, g.height);
  final atlas = await _PatternViewState._buildAtlas(const []);
  final fabric = darkFabric ? _PatternPainter._fabricDark : _PatternPainter._fabricLight;
  final rec = ui.PictureRecorder();
  _PatternPainter(
    data: PatternPaintData(grid: g, colors: data.colors, symbols: const [], gridVersion: 0),
    viewport: vp,
    mode: hoop ? PatternViewMode.hoop : PatternViewMode.fabric,
    darkFabric: darkFabric,
    colorImage: colors,
    photoImage: null,
    overlayImage: null,
    atlas: atlas,
    workBg: hoop ? const Color(0xFFFFFFFF) : fabric,
    export: true,
    stitched: kind == PatternImageKind.progress ? data.progress : null,
  ).paint(Canvas(rec), size);
  final picture = rec.endRecording();
  final image = await picture.toImage(size.width.round(), size.height.round());
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  picture.dispose();
  image.dispose();
  colors.dispose();
  atlas.dispose();
  vp.dispose();
  if (png == null) throw StateError('Görsel üretilemedi');
  return png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes);
}
