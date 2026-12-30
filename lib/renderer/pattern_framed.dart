part of 'pattern_view.dart';

enum FrameStyle { lightWood, darkWood, black, white }

enum WallColor { light, green, dark }

/// Çerçeveli görünümün seçenekleri. [onWall]: gerçek ölçüsüyle bir odada; değilse yakından.
class FramedLook {
  const FramedLook({required this.framing, required this.style, required this.wall, required this.onWall, this.darkFabric = false});

  final Framing framing;
  final FrameStyle style;
  final WallColor wall;
  final bool onWall;
  final bool darkFabric;

  double get _long => math.max(framing.outerW, framing.outerH);

  @override
  bool operator ==(Object other) =>
      other is FramedLook && other.framing == framing && other.style == style && other.wall == wall && other.onWall == onWall && other.darkFabric == darkFabric;

  @override
  int get hashCode => Object.hash(framing, style, wall, onWall, darkFabric);

  /// Küçük iş rafta bir kupanın, büyük iş kanepenin yanında gösterilir; ikisi de gerçek ölçüsündedir.
  bool get onShelf => _long <= 35;

  static const double sofaCm = 200, mugCm = 10;

  /// Görselin gösterdiği alan (cm).
  Size get _areaCm {
    if (!onWall) {
      final gap = 0.14 * _long;
      return Size(framing.outerW + 2 * gap, framing.outerH + 2 * gap);
    }
    if (onShelf) return Size.square(clampSpan(_long * 2.4, 40, 84));
    final w = math.max(240.0, framing.outerW * 1.3);
    return Size(w, math.max(w, framing.outerH + 140));
  }

  /// Uzun kenarı [longSide] olan görselin boyutu (piksel).
  Size sizeFor(double longSide) {
    final a = _areaCm, k = longSide / a.longestSide;
    return Size((a.width * k).roundToDouble(), (a.height * k).roundToDouble());
  }
}

/// Bitmiş işin çerçeveli görseli. Kaynak fotoğrafı, proje adı veya başka bir bilgi içermez.
Future<ui.Image> renderFramed(PatternPaintData data, FramedLook look, {required double longSide}) async {
  final size = look.sizeFor(longSide);
  final cell = look.framing.patternW * size.width / look._areaCm.width / data.grid.width;
  final stitches = await _stitchImage(data, cell, dark: look.darkFabric);
  final rec = ui.PictureRecorder();
  _FramedScene(Canvas(rec), size, look, stitches).draw();
  final picture = rec.endRecording();
  try {
    return await picture.toImage(size.width.round(), size.height.round());
  } finally {
    picture.dispose();
    stitches.dispose();
  }
}

/// İlmekler tek başına, zemini saydam. Bir hücre görselde [cell] piksel kaplayacak: küçük çarpılar iki kat büyük
/// çizilir ki küçültülünce pürüzsüz dursun; çarpı seçilmeyecek kadar küçükse hücre başına tek renk yeter.
Future<ui.Image> _stitchImage(PatternPaintData data, double cell, {required bool dark}) async {
  final g = data.grid;
  if (cell < 3) return _PatternViewState._buildImage(_PatternViewState._colorPixels(data), g.width, g.height);
  final s = (cell < 8 ? cell * 2 : cell).ceilToDouble();
  final atlas = await _PatternViewState._buildAtlas(const []);
  final vp = PatternViewport()
    ..cols = g.width
    ..rows = g.height
    ..scale = s
    ..size = Size(g.width * s, g.height * s);
  final rec = ui.PictureRecorder();
  _PatternPainter(
    data: PatternPaintData(grid: g, colors: data.colors, symbols: const [], gridVersion: 0),
    viewport: vp,
    mode: PatternViewMode.fabric,
    darkFabric: dark,
    colorImage: null,
    photoImage: null,
    overlayImage: null,
    atlas: atlas,
    workBg: kFabricLight,
    export: true,
  )._drawStitches(Canvas(rec), 0, 0, g.width, g.height);
  final picture = rec.endRecording();
  try {
    return await picture.toImage(vp.size.width.round(), vp.size.height.round());
  } finally {
    picture.dispose();
    atlas.dispose();
    vp.dispose();
  }
}

/// [renderFramed] sonucunun PNG dosyası.
Future<Uint8List> renderFramedPng(PatternPaintData data, FramedLook look, {double longSide = 2048}) async {
  final image = await renderFramed(data, look, longSide: longSide);
  try {
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    if (png == null) throw StateError('Görsel üretilemedi');
    return Uint8List.sublistView(png);
  } finally {
    image.dispose();
  }
}

/// Sahne cm ile çizilir; [k] bir cm'nin piksel karşılığıdır.
class _FramedScene {
  _FramedScene(this.canvas, this.size, this.look, this.stitches) : k = size.width / look._areaCm.width;

  final Canvas canvas;
  final Size size;
  final FramedLook look;
  final ui.Image stitches;
  final double k;

  Framing get f => look.framing;

  Rect _cm(double x, double y, double w, double h) => Rect.fromLTWH(x * k, y * k, w * k, h * k);
  Paint _fill(int argb) => Paint()..color = Color(argb);
  void _box(double x, double y, double w, double h, double r, int argb) =>
      canvas.drawRRect(RRect.fromRectAndRadius(_cm(x, y, w, h), Radius.circular(r * k)), _fill(argb));

  void draw() {
    final wall = switch (look.wall) {
      WallColor.light => const Color(0xFFEFE9E0),
      WallColor.green => const Color(0xFFA9B8A4),
      WallColor.dark => const Color(0xFF47525C),
    };
    final all = Offset.zero & size;
    canvas
      ..drawRect(all, Paint()..color = wall)
      // Işık sol üstten gelir; bütün gölgeler sağ alta düşer.
      ..drawRect(
        all,
        Paint()..shader = ui.Gradient.radial(Offset(size.width * 0.3, size.height * 0.2), size.longestSide, const [Color(0x22FFFFFF), Color(0x1E000000)]),
      );
    final a = look._areaCm;
    if (!look.onWall) {
      _work((a.width - f.outerW) / 2, (a.height - f.outerH) / 2);
    } else if (look.onShelf) {
      _shelf(a);
    } else {
      _room(a);
    }
  }

  void _shadow(Rect r, double cm) => canvas.drawRect(
    r.shift(Offset(cm * 0.5, cm * 0.9) * k),
    Paint()
      ..color = const Color(0x59000000)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, cm * k * 0.55),
  );

  void _shelf(Size a) {
    final board = a.height * 0.54 + f.outerH / 2;
    final left = (a.width - f.outerW) / 2 - a.width * 0.08;
    _shadow(_cm(a.width * 0.04, board, a.width * 0.92, 2.6), 3);
    // Raf işten sonra çizilir: işin gölgesi duvarda kalır, rafın önüne düşmez.
    _work(left, board - f.outerH, shadowCm: 1.6);
    _box(a.width * 0.04, board, a.width * 0.92, 2.6, 0.3, 0xFFB98A5E);
    _box(a.width * 0.04, board, a.width * 0.92, 0.6, 0.3, 0xFFD0A478);
    // Kupa: ağzıyla birlikte 8 × 10 cm.
    final x = math.min(left + f.outerW + 3, a.width * 0.96 - 12);
    const h = FramedLook.mugCm;
    canvas.drawOval(
      _cm(x + 6.4, board - h * 0.78, 4.6, h * 0.52),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1 * k
        ..color = const Color(0xFFC9D3D6),
    );
    _box(x, board - h + 0.8, 8, h - 0.8, 1, 0xFFDDE5E6);
    canvas.drawRRect(RRect.fromRectAndCorners(_cm(x + 5.8, board - h + 0.8, 2.2, h - 0.8), bottomRight: Radius.circular(k)), _fill(0xFFC9D3D6));
    canvas.drawOval(_cm(x, board - h, 8, 1.6), _fill(0xFFF4F7F7));
    canvas.drawOval(_cm(x + 0.6, board - h + 0.3, 6.8, 1), _fill(0xFF6B4A36));
  }

  void _room(Size a) {
    const floor = 24.0, sofa = FramedLook.sofaCm, high = 82.0;
    final ground = a.height - floor;
    canvas
      ..drawRect(_cm(0, ground, a.width, floor), _fill(0xFFB08D69))
      ..drawRect(_cm(0, ground, a.width, 1), _fill(0x33000000))
      ..drawRect(_cm(0, ground - 9, a.width, 9), _fill(0xFFF7F4EF))
      ..drawRect(_cm(0, ground - 9, a.width, 0.7), _fill(0x22000000));
    final x = (a.width - sofa) / 2, base = ground + 11, top = base - high;
    _work((a.width - f.outerW) / 2, top - 20 - f.outerH);
    canvas.drawOval(
      _cm(x + 2, base - 5, sofa - 2, 10),
      Paint()
        ..color = const Color(0x55000000)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 3 * k),
    );
    for (final leg in [x + 12, x + sofa - 17]) {
      _box(leg, base - 12, 5, 12, 0.8, 0xFF5B4030);
    }
    _box(x + 8, top, sofa - 16, 62, 9, 0xFF8A97A0); // arkalık
    for (final i in [0, 1]) {
      _box(x + 22 + i * 79, top + 8, 77, 40, 7, 0xFF97A4AC); // sırt minderi
      _box(x + 22 + i * 79, top + 40, 77, 19, 5, 0xFFA5B1B8); // oturma minderi
    }
    _box(x + 14, top + 56, sofa - 28, 17, 4, 0xFF7E8B94);
    for (final arm in [x, x + sofa - 25]) {
      _box(arm, top + 22, 25, 52, 8, 0xFF8E9BA4); // kolçak
      _box(arm + 2, top + 23, 21, 7, 3.5, 0xFF9CA8B0);
    }
    _box(x + 30, top + 14, 36, 34, 7, 0xFFA64D69); // yastık
  }

  /// Çerçeve, karton, kumaş ve ilmekler; sol üst köşesi (x, y).
  void _work(double x, double y, {double? shadowCm}) {
    final outer = _cm(x, y, f.outerW, f.outerH);
    _shadow(outer, shadowCm ?? clampSpan(math.max(f.outerW, f.outerH) * 0.045, 0.8, 4));
    final inner = _cm(x + f.moulding, y + f.moulding, f.openingW, f.openingH);
    _moulding(outer, inner);
    canvas.drawRect(inner, _fill(f.hasMat ? 0xFFFBF8F2 : 0xFFFFFFFF));
    final window = Rect.fromCenter(center: inner.center, width: f.windowW * k, height: f.windowH * k);
    canvas.drawRect(window, Paint()..color = look.darkFabric ? _PatternPainter._fabricDark : kFabricLight);
    _stitches(window);
    if (f.hasMat) {
      // Kartonun eğik kesilmiş kenarı.
      _inset(window, 0.45, 0x2E000000);
      canvas.drawRect(
        window,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1, 0.14 * k)
          ..color = const Color(0xFFFFFFFF),
      );
    }
    _inset(inner, math.min(0.9, f.moulding * 0.5), 0x47000000);
  }

  /// Dört çıta, köşelerde 45° birleşir; ışık alan ve gölgede kalan kenarlar ayrı tondadır.
  void _moulding(Rect o, Rect i) {
    final (light, face, dark) = switch (look.style) {
      FrameStyle.lightWood => (0xFFDDB88C, 0xFFCDA475, 0xFFB38A5D),
      FrameStyle.darkWood => (0xFF7A5238, 0xFF67432D, 0xFF513322),
      FrameStyle.black => (0xFF45454A, 0xFF323236, 0xFF222226),
      FrameStyle.white => (0xFFFFFFFF, 0xFFF1EFEB, 0xFFDAD6CF),
    };
    void side(List<Offset> points, int color) => canvas.drawPath(Path()..addPolygon(points, true), _fill(color));
    side([o.topLeft, o.topRight, i.topRight, i.topLeft], light);
    side([o.topLeft, i.topLeft, i.bottomLeft, o.bottomLeft], face);
    side([o.topRight, o.bottomRight, i.bottomRight, i.topRight], face);
    side([o.bottomLeft, i.bottomLeft, i.bottomRight, o.bottomRight], dark);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, 0.08 * k)
      ..color = const Color(0x40000000);
    canvas
      ..drawRect(o, line)
      ..drawRect(i, line)
      ..drawRect(Rect.lerp(o, i, 0.35)!, line..color = const Color(0x1F000000));
  }

  /// Üst ve sol kenarın içeriye düşen gölgesi.
  void _inset(Rect r, double cm, int argb) {
    final d = cm * k, c = Color(argb), none = Color(argb & 0xFFFFFF);
    canvas
      ..drawRect(Rect.fromLTWH(r.left, r.top, r.width, d), Paint()..shader = ui.Gradient.linear(r.topLeft, r.topLeft.translate(0, d), [c, none]))
      ..drawRect(Rect.fromLTWH(r.left, r.top, d, r.height), Paint()..shader = ui.Gradient.linear(r.topLeft, r.topLeft.translate(d, 0), [c, none]));
  }

  void _stitches(Rect window) {
    canvas
      ..save()
      ..clipRect(window)
      ..drawImageRect(
        stitches,
        Rect.fromLTWH(0, 0, stitches.width.toDouble(), stitches.height.toDouble()),
        Rect.fromCenter(center: window.center, width: f.patternW * k, height: f.patternH * k),
        Paint()..filterQuality = FilterQuality.medium,
      )
      ..restore();
  }
}
