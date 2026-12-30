import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/framing.dart';
import '../domain/grid.dart';
import '../domain/math_util.dart';
import 'film_canvas.dart';

part 'film_layers.dart';
part 'pattern_framed.dart';
part 'pattern_image.dart';
part 'pattern_overlay.dart';

/// Açık kumaş zemini: işlenmeyen hücreler desende, önizlemede ve kırpma ekranında aynı görünür.
const kFabricLight = Color(0xFFF3EFE6);

enum PatternViewMode { photo, symbols, fabric, hoop }

/// [select]: tek parmakla dikdörtgen alan seçilir; parmak kalkınca [PatternView.onSelect] çağrılır.
enum PointerMode { move, mark, edit, select }

/// Yakınlaştırma ve konum. Sekmeler arasında paylaşılır: aynı bölge ve yakınlaştırma korunur.
class PatternViewport extends ChangeNotifier {
  double scale = 0; // hücre başına piksel
  Offset offset = Offset.zero; // (0,0) hücresinin ekran konumu
  Size size = Size.zero;
  int cols = 0, rows = 0;

  bool get ready => scale > 0;
  double get minScale {
    if (size.isEmpty || cols == 0) return 0.5;
    final base = math.min(size.width / cols, size.height / rows) * 0.5;
    return _hoop ? math.min(base, _hoopScale(size.shortestSide) * 0.8) : base;
  }

  static const double maxScale = 90;

  /// Sistem kenar hareketi payı (Android geri hareketi). Sığdırma bu payın içine yerleşir;
  /// ilk ve son sütun hareketle çakışmaz.
  EdgeInsets edgeInsets = EdgeInsets.zero;

  /// Üstteki ve soldaki cetvel şeritleri; altlarında kalan hücre görünmez sayılır.
  EdgeInsets rulers = EdgeInsets.zero;

  /// Kasnak görünümü: sığdırma, deseni saran halkayı da içine alır.
  bool _hoop = false;
  bool _disposed = false;

  /// Bundan küçük yükseklik/genişlik değişiminde (ör. panele bir satır eklenmesi) desen yerinden oynamaz.
  static const double _refitThreshold = 40;

  void attach(
    Size s,
    int c,
    int r, {
    double? savedScale,
    double? dx,
    double? dy,
    EdgeInsets insets = EdgeInsets.zero,
    EdgeInsets rulers = EdgeInsets.zero,
    bool hoop = false,
  }) {
    final changedGrid = c != cols || r != rows;
    final resized = (s.width - size.width).abs() > _refitThreshold || (s.height - size.height).abs() > _refitThreshold;
    // Desenin tamamı görünürken alan değişirse (kasnak, cetvel, tam ekran, döndürme) yeniden sığdırılır;
    // kullanıcı bir bölgeye yakınlaştıysa o bölge korunur.
    final refit = ready && !changedGrid && (resized || insets != edgeInsets || rulers != this.rulers || hoop != _hoop) && _wholeVisible;
    edgeInsets = insets;
    this.rulers = rulers;
    _hoop = hoop;
    size = s;
    cols = c;
    rows = r;
    if (!ready || changedGrid) {
      if (savedScale != null && dx != null && dy != null && savedScale > 0) {
        scale = savedScale;
        offset = Offset(dx, dy);
        _keepVisible(); // kayıt başka ekran boyutundan (döndürme, yedek) gelmiş olabilir
      } else {
        fit();
      }
    } else if (refit) {
      _fit();
      // Yerleşim sırasında dinleyiciler yeniden kurulamaz; haber kare bitince verilir.
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (!_disposed) notifyListeners();
      });
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  bool get _wholeVisible {
    if (size.isEmpty || cols == 0) return false;
    return offset.dx >= -1 && offset.dy >= -1 && offset.dx + cols * scale <= size.width + 1 && offset.dy + rows * scale <= size.height + 1;
  }

  /// Halkanın dış çapı [side] piksele sığacak ölçek (bkz. [_hoopRadius]).
  double _hoopScale(double side) => math.max(0.1, (side - 14) / (_diagonal(cols, rows) + 2 * _hoopMargin + 3.2));

  void fit() {
    _fit();
    notifyListeners();
  }

  void _fit() {
    if (size.isEmpty || cols == 0) return;
    // Pay alanın yarısını aşamaz; dar ekranda sığdırma bozulmaz.
    final left = math.min(math.max(edgeInsets.left, rulers.left), size.width / 4), right = math.min(edgeInsets.right, size.width / 4);
    final top = math.min(rulers.top, size.height / 4);
    final w = size.width - left - right, h = size.height - top;
    scale = _hoop ? _hoopScale(math.min(w, h)) : math.min(w / cols, h / rows) * 0.94;
    offset = Offset(left + (w - cols * scale) / 2, top + (h - rows * scale) / 2);
  }

  void zoomAt(Offset focal, double factor) {
    final ns = clampSpan(scale * factor, math.min(minScale, maxScale), maxScale);
    final k = ns / scale;
    offset = focal - (focal - offset) * k;
    scale = ns;
    _keepVisible();
    notifyListeners();
  }

  void panBy(Offset d) {
    offset += d;
    _keepVisible();
    notifyListeners();
  }

  /// Desen görünür alandan tümüyle çıkamaz; kenarda en az bu kadarı kalır.
  void _keepVisible() {
    if (size.isEmpty || cols == 0 || scale <= 0) return;
    final w = cols * scale, h = rows * scale;
    final mx = math.min(48.0, math.min(w, size.width) / 2), my = math.min(48.0, math.min(h, size.height) / 2);
    offset = Offset(clampSpan(offset.dx, mx - w, size.width - mx), clampSpan(offset.dy, my - h, size.height - my));
  }

  /// Hücreyi görünür alana getirir.
  void reveal(int x, int y) {
    final r = Rect.fromLTWH(offset.dx + x * scale, offset.dy + y * scale, scale, scale);
    var dx = 0.0, dy = 0.0;
    if (r.left < rulers.left) dx = rulers.left - r.left + scale;
    if (r.right > size.width) dx = size.width - r.right - scale;
    if (r.top < rulers.top) dy = rulers.top - r.top + scale;
    if (r.bottom > size.height) dy = size.height - r.bottom - scale;
    if (dx != 0 || dy != 0) panBy(Offset(dx, dy));
  }

  int? cellAt(Offset p) {
    if (!ready) return null;
    final x = ((p.dx - offset.dx) / scale).floor();
    final y = ((p.dy - offset.dy) / scale).floor();
    if (x < 0 || y < 0 || x >= cols || y >= rows) return null;
    return y * cols + x;
  }

  /// [p] desenin dışındaysa en yakın kenar hücresi.
  int? cellNear(Offset p) {
    if (!ready) return null;
    final x = ((p.dx - offset.dx) / scale).floor().clamp(0, cols - 1);
    final y = ((p.dy - offset.dy) / scale).floor().clamp(0, rows - 1);
    return y * cols + x;
  }

  bool inRuler(Offset p) => p.dx < rulers.left || p.dy < rulers.top;

  /// Hücre aralığını (uçlar dahil) ortaya getirir ve sembolleri okunacak kadar yakınlaşır.
  /// Aralık ekrana sığmıyorsa [anchor] hücresi ortalanır.
  void showCells({required int left, required int top, required int right, required int bottom, required int anchor, double readable = 20}) {
    if (!ready) return;
    if (scale < readable) scale = readable;
    final view = rulers.deflateRect(Offset.zero & size);
    final fits = (right - left + 3) * scale <= view.width && (bottom - top + 3) * scale <= view.height;
    final c = fits ? Offset((left + right + 1) / 2, (top + bottom + 1) / 2) : Offset(anchor % cols + 0.5, anchor ~/ cols + 0.5);
    offset = view.center - c * scale;
    _keepVisible();
    notifyListeners();
  }
}

double _diagonal(int cols, int rows) => math.sqrt((cols * cols + rows * rows).toDouble());

/// Desenin köşesi ile halka arasındaki boş kumaş (hücre).
const double _hoopMargin = 3;

/// Kasnak halkasının iç yarıçapı: deseni kırpmaz, köşeler halkanın içinde kalır.
double _hoopRadius(int cols, int rows, double scale) => (_diagonal(cols, rows) / 2 + _hoopMargin) * scale;

/// Çizim verisi. Sürüm numaraları önbellekleri geçersiz kılar.
class PatternPaintData {
  const PatternPaintData({
    required this.grid,
    required this.colors,
    required this.symbols,
    required this.gridVersion,
    this.source,
    this.progress,
    this.protect,
    this.highlight = const {},
    this.focusColor,
    this.marksVersion = 0,
    this.showProgress = false,
    this.showProtect = false,
    this.cursor,
    this.parked = const [],
  });

  final PatternGrid grid;
  final List<int> colors;
  final List<String> symbols;
  final int gridVersion;
  final Uint8List? source;
  final BitMask? progress;
  final BitMask? protect;
  final Set<int> highlight;
  final int? focusColor;
  final int marksVersion;
  final bool showProgress;
  final bool showProtect;
  final int? cursor;

  /// İpliği bırakılan hücreler; her yakınlaştırmada görünür.
  final List<int> parked;
}

class PatternView extends StatefulWidget {
  const PatternView({
    super.key,
    required this.data,
    required this.viewport,
    this.mode = PatternViewMode.symbols,
    this.pointerMode = PointerMode.move,
    this.darkFabric = false,
    this.showRulers = false,
    this.onSelect,
    this.onTap,
    this.onStrokeStart,
    this.onStrokeCell,
    this.onStrokeEnd,
    this.onStrokeCancel,
    this.onViewportSettled,
    this.semanticsLabel,
    this.semanticsValue,
    this.onSemanticsTap,
    this.semanticsActions,
    this.savedScale,
    this.savedDx,
    this.savedDy,
  });

  final PatternPaintData data;
  final PatternViewport viewport;
  final PatternViewMode mode;
  final PointerMode pointerMode;
  final bool darkFabric;

  /// Üstte sütun, solda satır numaraları; kaydırma ve yakınlaştırmada yerinde kalır.
  final bool showRulers;

  /// [PointerMode.select] ile seçilen alanın iki köşesi.
  final void Function(int from, int to)? onSelect;
  final void Function(int index)? onTap;
  final VoidCallback? onStrokeStart;
  final void Function(int index)? onStrokeCell;
  final VoidCallback? onStrokeEnd;
  final VoidCallback? onStrokeCancel;
  final VoidCallback? onViewportSettled;
  final String? semanticsLabel;

  /// Ekran okuyucu: imleçteki hücre, çift dokunma ve imleci taşıma eylemleri.
  final String? semanticsValue;
  final VoidCallback? onSemanticsTap;
  final Map<CustomSemanticsAction, VoidCallback>? semanticsActions;
  final double? savedScale;
  final double? savedDx;
  final double? savedDy;

  @override
  State<PatternView> createState() => _PatternViewState();
}

/// Hücre başına bir pikselli önbellek görseli.
class _Layer {
  _Layer(this.pixels);
  final Uint8List Function(PatternPaintData) pixels;
  ui.Image? image;
  Object? key;
  bool busy = false;
}

class _PatternViewState extends State<PatternView> {
  final _color = _Layer(_colorPixels);
  final _overlay = _Layer(_overlayPixels);
  ui.Image? _photoImage;
  ui.Image? _atlas;
  Object? _photoKey;
  String _atlasKey = '';

  final Map<int, Offset> _pointers = {};
  Offset? _downPos;

  /// Bu dokunuş sırasında ikinci bir parmak değdi; bütün parmaklar kalkıp yeni dokunuş başlayana kadar çizim yok.
  bool _multiTouch = false;
  bool _stroking = false;
  Offset _lastPoint = Offset.zero;
  Offset _lastFocal = Offset.zero;
  double _lastScale = 1;
  int? _lastCell;
  final ValueNotifier<(int, int)?> _selection = ValueNotifier(null);
  final _RulerLabels _labels = _RulerLabels();

  @override
  void initState() {
    super.initState();
    _refreshCaches();
  }

  @override
  void didUpdateWidget(covariant PatternView old) {
    super.didUpdateWidget(old);
    _refreshCaches();
  }

  @override
  void dispose() {
    _color.image?.dispose();
    _photoImage?.dispose();
    _overlay.image?.dispose();
    _atlas?.dispose();
    _selection.dispose();
    _labels.dispose();
    super.dispose();
  }

  /// Katmanı gerekirse yeniler. Aynı anda tek görsel üretilir; üretim sürerken gelen değişiklikler
  /// birikir ve bitince son durum çizilir. Böylece hızlı işaretlemede ara sonuçlar da görünür.
  void _refreshLayer(_Layer layer, Object key) {
    if (layer.key == key) return;
    layer.key = key;
    if (!layer.busy) _buildLayer(layer);
  }

  Future<void> _buildLayer(_Layer layer) async {
    layer.busy = true;
    final key = layer.key, d = widget.data, w = d.grid.width, h = d.grid.height;
    final img = await _buildImage(layer.pixels(d), w, h);
    layer.busy = false;
    if (!mounted) return img.dispose();
    final g = widget.data.grid;
    if (g.width == w && g.height == h) {
      setState(() {
        layer.image?.dispose();
        layer.image = img;
      });
    } else {
      img.dispose();
    }
    if (layer.key != key) unawaited(_buildLayer(layer));
  }

  void _refreshCaches() {
    final d = widget.data;
    _refreshLayer(_color, d.gridVersion);
    final pk = d.source == null ? null : Object.hash(identityHashCode(d.source), d.grid.width, d.grid.height);
    if (pk != _photoKey) {
      _photoKey = pk;
      if (d.source != null && d.source!.length == d.grid.length * 3) {
        final rgba = Uint8List(d.grid.length * 4);
        for (var i = 0; i < d.grid.length; i++) {
          rgba[i * 4] = d.source![i * 3];
          rgba[i * 4 + 1] = d.source![i * 3 + 1];
          rgba[i * 4 + 2] = d.source![i * 3 + 2];
          rgba[i * 4 + 3] = d.grid.cells[i] == kEmptyCell ? 0 : 255;
        }
        _buildImage(rgba, d.grid.width, d.grid.height).then((img) {
          if (!mounted || _photoKey != pk) return img.dispose();
          setState(() {
            _photoImage?.dispose();
            _photoImage = img;
          });
        });
      }
    }
    _refreshLayer(
      _overlay,
      '${d.gridVersion}/${d.marksVersion}/${d.focusColor}/${d.showProgress}/${d.showProtect}/${d.highlight.length}/${identityHashCode(d.highlight)}',
    );
    final ak = d.symbols.join('\u0000');
    if (ak != _atlasKey) {
      _atlasKey = ak;
      _buildAtlas(d.symbols).then((img) {
        if (!mounted || _atlasKey != ak) return img.dispose();
        setState(() {
          _atlas?.dispose();
          _atlas = img;
        });
      });
    }
  }

  static Uint8List _colorPixels(PatternPaintData d) {
    final n = d.grid.length;
    final px = Uint8List(n * 4);
    for (var i = 0; i < n; i++) {
      final c = d.grid.cells[i];
      if (c == kEmptyCell || c >= d.colors.length) continue;
      final rgb = d.colors[c];
      px[i * 4] = (rgb >> 16) & 0xFF;
      px[i * 4 + 1] = (rgb >> 8) & 0xFF;
      px[i * 4 + 2] = rgb & 0xFF;
      px[i * 4 + 3] = 255;
    }
    return px;
  }

  static Uint8List _overlayPixels(PatternPaintData d) {
    final n = d.grid.length;
    final px = Uint8List(n * 4);
    for (var i = 0; i < n; i++) {
      final c = d.grid.cells[i];
      var r = 0, g = 0, b = 0, a = 0;
      if (d.focusColor != null && c != d.focusColor) {
        r = 250;
        g = 246;
        b = 240;
        a = 205;
      }
      if (d.showProgress && c != kEmptyCell && d.progress != null && d.progress![i]) {
        // Tamamlanan: adaçayı örtü (ayrıca çizgiyle de gösterilir).
        r = 122;
        g = 156;
        b = 112;
        a = 170;
      }
      if (d.showProtect && d.protect != null && d.protect![i]) {
        r = 60;
        g = 110;
        b = 200;
        a = 120;
      }
      if (d.highlight.contains(i)) {
        r = 220;
        g = 0;
        b = 140;
        a = 150;
      }
      px[i * 4] = r;
      px[i * 4 + 1] = g;
      px[i * 4 + 2] = b;
      px[i * 4 + 3] = a;
    }
    return px;
  }

  static Future<ui.Image> _buildImage(Uint8List rgba, int w, int h) {
    final c = Completer<ui.Image>();
    ui.decodeImageFromPixels(rgba, w, h, ui.PixelFormat.rgba8888, c.complete);
    return c.future;
  }

  static const double _sprite = 64;

  /// Sprite sayfası: 0 = çarpı ilmek (gri tonlu, renkle çarpılır), 1.. = beyaz semboller.
  static Future<ui.Image> _buildAtlas(List<String> symbols) async {
    final rec = ui.PictureRecorder();
    final canvas = Canvas(rec);
    const s = _sprite;
    // Alt çapraz "\" biraz koyu, üst çapraz "/" açık: tutarlı üst ip yönü. Gölge fazla olursa krem ve beyaz
    // ilmekler gri taramaya döner; ip kumaşı gerçekte olduğu gibi büyük ölçüde örter.
    final under = Paint()
      ..color = const Color(0xFFD9D9D9)
      ..strokeWidth = s * 0.32
      ..strokeCap = StrokeCap.round;
    final over = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..strokeWidth = s * 0.32
      ..strokeCap = StrokeCap.round;
    final sheen = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..strokeWidth = s * 0.06
      ..strokeCap = StrokeCap.round;
    const m = s * 0.2;
    canvas.drawLine(const Offset(m, m), const Offset(s - m, s - m), under);
    canvas.drawLine(const Offset(m, s - m), const Offset(s - m, m), over);
    canvas.drawLine(const Offset(m + 6, s - m - 10), const Offset(s - m - 10, m + 6), sheen);
    for (var i = 0; i < symbols.length; i++) {
      final tp = TextPainter(
        text: TextSpan(
          text: symbols[i],
          style: TextStyle(
            fontFamily: 'NotoSans',
            fontWeight: FontWeight.w700,
            fontSize: symbols[i].runes.length > 1 ? s * 0.5 : s * 0.72,
            color: const Color(0xFFFFFFFF),
            height: 1,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final ox = (i + 1) * s;
      tp.paint(canvas, Offset(ox + (s - tp.width) / 2, (s - tp.height) / 2));
    }
    final pic = rec.endRecording();
    final img = await pic.toImage(((symbols.length + 1) * s).toInt(), s.toInt());
    pic.dispose();
    return img;
  }

  // ------------------------------------------------------------- jestler

  void _touchLine(Offset a, Offset b) {
    final vp = widget.viewport;
    final dist = (b - a).distance;
    final steps = math.max(1, (dist / math.max(2.0, vp.scale / 3)).ceil());
    for (var k = 0; k <= steps; k++) {
      final p = Offset.lerp(a, b, k / steps)!;
      final c = vp.inRuler(p) ? null : vp.cellAt(p);
      if (c != null && c != _lastCell) {
        _lastCell = c;
        widget.onStrokeCell?.call(c);
      }
    }
    _lastPoint = b;
  }

  void _cancelStroke() {
    _selection.value = null;
    if (!_stroking) return;
    _stroking = false;
    widget.onStrokeCancel?.call();
  }

  /// Yalnızca yatay kenar hareketi payı; dikey pay alt gezinme çubuğunun altında kalır.
  static EdgeInsets _gestureInsets(BuildContext context) {
    final g = MediaQuery.maybeSystemGestureInsetsOf(context) ?? EdgeInsets.zero;
    return EdgeInsets.only(left: g.left, right: g.right);
  }

  @override
  Widget build(BuildContext context) {
    final vp = widget.viewport;
    final d = widget.data;
    return LayoutBuilder(
      builder: (context, cons) {
        final size = Size(cons.maxWidth, cons.maxHeight);
        final font = MediaQuery.textScalerOf(context).scale(10).clamp(10.0, 14.0);
        final rulers = widget.showRulers ? _rulerInsets(font, d.grid.height) : EdgeInsets.zero;
        vp.attach(
          size,
          d.grid.width,
          d.grid.height,
          savedScale: widget.savedScale,
          dx: widget.savedDx,
          dy: widget.savedDy,
          insets: _gestureInsets(context),
          rulers: rulers,
          hoop: widget.mode == PatternViewMode.hoop,
        );
        final dark = Theme.of(context).brightness == Brightness.dark;
        final scheme = Theme.of(context).colorScheme;
        return Listener(
          onPointerDown: (e) {
            _pointers[e.pointer] = e.localPosition;
            if (_pointers.length == 1) {
              _downPos = e.localPosition;
              _multiTouch = false;
            } else {
              _multiTouch = true;
              _cancelStroke();
            }
          },
          onPointerUp: (e) => _pointers.remove(e.pointer),
          onPointerCancel: (e) {
            _pointers.remove(e.pointer);
            _cancelStroke();
          },
          onPointerSignal: (e) {
            if (e is PointerScrollEvent) {
              vp.zoomAt(e.localPosition, math.exp(-e.scrollDelta.dy / 400));
              widget.onViewportSettled?.call();
            }
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            // Ekran okuyucunun çift dokunması konumsuzdur ve sol üst hücreye düşerdi;
            // eylemler aşağıdaki Semantics'ten imleçteki hücreye uygulanır.
            excludeFromSemantics: true,
            onTapUp: (dt) {
              final c = vp.inRuler(dt.localPosition) ? null : vp.cellAt(dt.localPosition);
              if (c != null) widget.onTap?.call(c);
            },
            onScaleStart: (s) {
              // Cetvelden başlayan sürükleme deseni işaretlemez, yalnız kaydırır.
              final drawing = widget.pointerMode != PointerMode.move && !vp.inRuler(_downPos ?? s.localFocalPoint);
              // İki parmakla yakınlaştırmadan sonra kalan parmak çizim başlatmaz, yalnız kaydırır:
              // yoksa ilk dokunuş noktasından parmağa kadar bir çizgi işaretlenirdi.
              if (drawing && s.pointerCount == 1 && _pointers.length <= 1 && !_multiTouch) {
                if (widget.pointerMode == PointerMode.select) {
                  final a = vp.cellNear(_downPos ?? s.localFocalPoint), b = vp.cellNear(s.localFocalPoint);
                  if (a != null && b != null) _selection.value = (a, b);
                  return;
                }
                _stroking = true;
                _lastCell = null;
                widget.onStrokeStart?.call();
                _touchLine(_downPos ?? s.localFocalPoint, s.localFocalPoint);
              } else {
                _lastFocal = s.localFocalPoint;
                _lastScale = 1;
              }
            },
            onScaleUpdate: (s) {
              final sel = _selection.value;
              if (sel != null) {
                if (s.pointerCount > 1) {
                  _selection.value = null;
                  _lastFocal = s.localFocalPoint;
                  _lastScale = s.scale;
                } else {
                  _selection.value = (sel.$1, vp.cellNear(s.localFocalPoint) ?? sel.$2);
                }
                return;
              }
              if (_stroking) {
                if (s.pointerCount > 1) {
                  _cancelStroke();
                  _lastFocal = s.localFocalPoint;
                  _lastScale = s.scale;
                  return;
                }
                _touchLine(_lastPoint, s.localFocalPoint);
                return;
              }
              if (s.scale != _lastScale) vp.zoomAt(s.localFocalPoint, s.scale / _lastScale);
              vp.panBy(s.localFocalPoint - _lastFocal);
              _lastFocal = s.localFocalPoint;
              _lastScale = s.scale;
            },
            onScaleEnd: (s) {
              final sel = _selection.value;
              if (sel != null) {
                _selection.value = null;
                widget.onSelect?.call(sel.$1, sel.$2);
              } else if (_stroking) {
                _stroking = false;
                widget.onStrokeEnd?.call();
              } else {
                widget.onViewportSettled?.call();
              }
            },
            child: Semantics(
              container: true,
              label: widget.semanticsLabel,
              value: widget.semanticsValue,
              liveRegion: widget.semanticsValue != null,
              image: true,
              onTap: widget.onSemanticsTap,
              customSemanticsActions: widget.semanticsActions,
              child: ClipRect(
                child: CustomPaint(
                  size: size,
                  painter: _PatternPainter(
                    data: d,
                    viewport: vp,
                    mode: widget.mode,
                    darkFabric: widget.darkFabric,
                    colorImage: _color.image,
                    photoImage: _photoImage,
                    overlayImage: _overlay.image,
                    atlas: _atlas,
                    workBg: dark ? const Color(0xFF262626) : const Color(0xFFE9E7E4),
                  ),
                  foregroundPainter: _OverlayPainter(
                    viewport: vp,
                    selection: _selection,
                    labels: _labels,
                    rulers: rulers,
                    font: font,
                    cursor: d.cursor,
                    background: scheme.surface,
                    text: scheme.onSurfaceVariant,
                    accent: scheme.primary,
                    onAccent: scheme.onPrimary,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PatternPainter extends CustomPainter {
  _PatternPainter({
    required this.data,
    required this.viewport,
    required this.mode,
    required this.darkFabric,
    required this.colorImage,
    required this.photoImage,
    required this.overlayImage,
    required this.atlas,
    required this.workBg,
    this.export = false,
    this.stitched,
  }) : super(repaint: viewport);

  final PatternPaintData data;
  final PatternViewport viewport;
  final PatternViewMode mode;
  final bool darkFabric;
  final ui.Image? colorImage;
  final ui.Image? photoImage;
  final ui.Image? overlayImage;
  final ui.Image? atlas;
  final Color workBg;

  /// Paylaşılan görsel: çerçeve ve imleç yok, ilmekler her ölçekte çarpı olarak çizilir.
  final bool export;

  /// Verilirse yalnız bu hücreler ilmek olarak, kalanlar soluk renkte çizilir (ilerleme görseli).
  final BitMask? stitched;

  static const _fabricDark = Color(0xFF2E2E33);

  @override
  void paint(Canvas canvas, Size size) {
    final g = data.grid;
    final s = viewport.scale;
    final o = viewport.offset;
    canvas.drawRect(Offset.zero & size, Paint()..color = workBg);
    if (s <= 0) return;
    final rect = Rect.fromLTWH(o.dx, o.dy, g.width * s, g.height * s);
    final x0 = math.max(0, (-o.dx / s).floor());
    final y0 = math.max(0, (-o.dy / s).floor());
    final x1 = math.max(x0, math.min(g.width, ((size.width - o.dx) / s).ceil()));
    final y1 = math.max(y0, math.min(g.height, ((size.height - o.dy) / s).ceil()));
    final pixel = Paint()..filterQuality = FilterQuality.none;
    final src = Rect.fromLTWH(0, 0, g.width.toDouble(), g.height.toDouble());
    final fabricMode = mode == PatternViewMode.fabric || mode == PatternViewMode.hoop;
    final fabricColor = darkFabric ? _fabricDark : kFabricLight;

    if (mode == PatternViewMode.hoop) {
      // Kasnak deseni kırpmaz: halka tüm grid'i içine alır.
      final c = rect.center;
      final r = _hoopRadius(g.width, g.height, s);
      canvas.drawCircle(c, r, Paint()..color = fabricColor);
      canvas.drawCircle(
        c,
        r + s * 0.8 + 3,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(6, s * 1.6)
          ..color = const Color(0xFFC49A6C),
      );
    }

    switch (mode) {
      case PatternViewMode.photo:
        if (photoImage != null) {
          canvas.drawImageRect(photoImage!, src, rect, pixel);
        } else if (colorImage != null) {
          canvas.drawImageRect(colorImage!, src, rect, pixel);
        }
      case PatternViewMode.symbols:
        canvas.drawRect(rect, Paint()..color = const Color(0xFFFFFFFF));
        if (colorImage != null) canvas.drawImageRect(colorImage!, src, rect, pixel);
        if (s >= 11 && atlas != null) _drawSymbols(canvas, x0, y0, x1, y1);
      case PatternViewMode.fabric:
      case PatternViewMode.hoop:
        if (mode == PatternViewMode.fabric) canvas.drawRect(rect, Paint()..color = fabricColor);
        if (stitched != null && colorImage != null) {
          canvas.drawImageRect(
            colorImage!,
            src,
            rect,
            Paint()
              ..filterQuality = FilterQuality.none
              ..color = const Color(0x40FFFFFF),
          );
        }
        // Ekrana sığmış desende ilmek 3–5 piksele iner; yüksek yoğunluklu ekranda çarpılar yine seçilir.
        if (atlas != null && (export || s >= 5 || (s >= 3 && (x1 - x0) * (y1 - y0) <= 20000))) {
          _drawFabricTexture(canvas, x0, y0, x1, y1);
          _drawStitches(canvas, x0, y0, x1, y1);
        } else if (colorImage != null) {
          canvas.drawImageRect(colorImage!, src, rect, pixel);
        }
    }

    if (overlayImage != null) canvas.drawImageRect(overlayImage!, src, rect, pixel);
    if (data.showProgress && s >= 8) _drawDoneMarks(canvas, x0, y0, x1, y1);
    if (export) return;
    if (!fabricMode && s >= 5) _drawGridLines(canvas, x0, y0, x1, y1);
    // Kasnakta desen kumaşın üstünde durur; çerçeve çizgisi kesilmiş bir parça gibi gösterirdi.
    if (mode != PatternViewMode.hoop) {
      canvas.drawRect(
        rect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = const Color(0xFF6B6060),
      );
    }
    if (data.parked.isNotEmpty) _drawParked(canvas, Rect.fromLTRB(-40, -40, size.width + 40, size.height + 40));
    final cur = data.cursor;
    if (cur != null && cur >= 0 && cur < g.length) {
      final cx = cur % g.width, cy = cur ~/ g.width;
      canvas.drawRect(
        Rect.fromLTWH(o.dx + cx * s, o.dy + cy * s, s, s).inflate(1),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = const Color(0xFFA64D69),
      );
    }
  }

  void _drawSymbols(Canvas canvas, int x0, int y0, int x1, int y1) {
    final g = data.grid;
    final s = viewport.scale, o = viewport.offset;
    const sp = _PatternViewState._sprite;
    final n = (x1 - x0) * (y1 - y0);
    final xf = Float32List(n * 4);
    final rects = Float32List(n * 4);
    final cols = Int32List(n);
    var k = 0;
    final k0 = s / sp;
    for (var y = y0; y < y1; y++) {
      for (var x = x0; x < x1; x++) {
        final c = g.at(x, y);
        if (c == kEmptyCell || c >= data.colors.length) continue;
        xf[k * 4] = k0;
        xf[k * 4 + 1] = 0;
        xf[k * 4 + 2] = o.dx + x * s;
        xf[k * 4 + 3] = o.dy + y * s;
        rects[k * 4] = (c + 1) * sp;
        rects[k * 4 + 1] = 0;
        rects[k * 4 + 2] = (c + 2) * sp;
        rects[k * 4 + 3] = sp;
        cols[k] = _contrast(data.colors[c]);
        k++;
      }
    }
    if (k == 0) return;
    canvas.drawRawAtlas(
      atlas!,
      Float32List.sublistView(xf, 0, k * 4),
      Float32List.sublistView(rects, 0, k * 4),
      Int32List.sublistView(cols, 0, k),
      BlendMode.modulate,
      null,
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  void _drawStitches(Canvas canvas, int x0, int y0, int x1, int y1) {
    final g = data.grid;
    final s = viewport.scale, o = viewport.offset;
    const sp = _PatternViewState._sprite;
    final n = (x1 - x0) * (y1 - y0);
    final xf = Float32List(n * 4);
    final rects = Float32List(n * 4);
    final cols = Int32List(n);
    var k = 0;
    final k0 = s / sp;
    for (var y = y0; y < y1; y++) {
      for (var x = x0; x < x1; x++) {
        final c = g.at(x, y);
        if (c == kEmptyCell || c >= data.colors.length) continue;
        if (stitched != null && !stitched![y * g.width + x]) continue;
        xf[k * 4] = k0;
        xf[k * 4 + 2] = o.dx + x * s;
        xf[k * 4 + 3] = o.dy + y * s;
        rects[k * 4 + 2] = sp;
        rects[k * 4 + 3] = sp;
        cols[k] = 0xFF000000 | data.colors[c];
        k++;
      }
    }
    if (k == 0) return;
    canvas.drawRawAtlas(
      atlas!,
      Float32List.sublistView(xf, 0, k * 4),
      Float32List.sublistView(rects, 0, k * 4),
      Int32List.sublistView(cols, 0, k),
      BlendMode.modulate,
      null,
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  void _drawFabricTexture(Canvas canvas, int x0, int y0, int x1, int y1) {
    final s = viewport.scale, o = viewport.offset;
    if (s < 8) return;
    final n = (x1 - x0 + 1) * (y1 - y0 + 1);
    final pts = Float32List(n * 2);
    var k = 0;
    for (var y = y0; y <= y1; y++) {
      for (var x = x0; x <= x1; x++) {
        pts[k++] = o.dx + x * s;
        pts[k++] = o.dy + y * s;
      }
    }
    canvas.drawRawPoints(
      ui.PointMode.points,
      pts,
      Paint()
        ..color = darkFabric ? const Color(0x55000000) : const Color(0x33000000)
        ..strokeWidth = math.max(1.5, s * 0.14)
        ..strokeCap = StrokeCap.round,
    );
  }

  static const _parkColor = Color(0xFFD84A00);

  /// Bırakılan iplik: yakında hücrenin çerçevesi ve köşesi (sembol okunur kalır), uzakta ipliğin rengini
  /// taşıyan ve ucu hücreyi gösteren iğne.
  void _drawParked(Canvas canvas, Rect visible) {
    final g = data.grid;
    final s = viewport.scale, o = viewport.offset;
    Paint line(Color c, double w) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeJoin = StrokeJoin.round
      ..color = c;
    const white = Color(0xFFFFFFFF);
    for (final i in data.parked) {
      if (i >= g.length) continue;
      final cell = Rect.fromLTWH(o.dx + (i % g.width) * s, o.dy + (i ~/ g.width) * s, s, s);
      if (!visible.overlaps(cell)) continue;
      if (s >= 20) {
        final box = cell.deflate(1.5);
        final corner = Path()
          ..moveTo(box.right - s * 0.42, box.top)
          ..lineTo(box.right, box.top)
          ..lineTo(box.right, box.top + s * 0.42)
          ..close();
        canvas
          ..drawRect(box, line(white, 5))
          ..drawPath(corner, line(white, 3))
          ..drawPath(corner, Paint()..color = _parkColor)
          ..drawRect(box, line(_parkColor, 2.5));
        continue;
      }
      const r = 7.0;
      final tip = cell.center, head = tip.translate(0, -r * 2.2);
      final pin = Path()
        ..moveTo(tip.dx, tip.dy)
        ..lineTo(head.dx - r * 0.9, head.dy + r * 0.45)
        ..arcToPoint(Offset(head.dx + r * 0.9, head.dy + r * 0.45), radius: const Radius.circular(r), largeArc: true)
        ..close();
      final color = g.cells[i] < data.colors.length ? data.colors[g.cells[i]] : 0xFFFFFF;
      canvas
        ..drawPath(pin, line(white, 5))
        ..drawPath(pin, Paint()..color = _parkColor)
        ..drawPath(pin, line(_parkColor, 1.5))
        ..drawCircle(head, r * 0.62, Paint()..color = white)
        ..drawCircle(head, r * 0.46, Paint()..color = Color(0xFF000000 | color));
    }
  }

  void _drawDoneMarks(Canvas canvas, int x0, int y0, int x1, int y1) {
    final p = data.progress;
    if (p == null) return;
    final g = data.grid;
    final s = viewport.scale, o = viewport.offset;
    final pts = <double>[];
    for (var y = y0; y < y1; y++) {
      for (var x = x0; x < x1; x++) {
        final i = y * g.width + x;
        if (g.cells[i] == kEmptyCell || !p[i]) continue;
        // Renk dışında çizgiyle de göster: köşegen işaret.
        pts
          ..add(o.dx + x * s + s * 0.2)
          ..add(o.dy + y * s + s * 0.8)
          ..add(o.dx + x * s + s * 0.8)
          ..add(o.dy + y * s + s * 0.2);
      }
    }
    if (pts.isEmpty) return;
    canvas.drawRawPoints(
      ui.PointMode.lines,
      Float32List.fromList(pts),
      Paint()
        ..color = const Color(0xFF2F4A2A)
        ..strokeWidth = math.max(1.2, s * 0.08)
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawGridLines(Canvas canvas, int x0, int y0, int x1, int y1) {
    final s = viewport.scale, o = viewport.offset;
    final thin = <double>[], bold = <double>[];
    final top = o.dy + y0 * s, bottom = o.dy + y1 * s, left = o.dx + x0 * s, right = o.dx + x1 * s;
    for (var x = x0; x <= x1; x++) {
      final list = x % 10 == 0 ? bold : thin;
      list
        ..add(o.dx + x * s)
        ..add(top)
        ..add(o.dx + x * s)
        ..add(bottom);
    }
    for (var y = y0; y <= y1; y++) {
      final list = y % 10 == 0 ? bold : thin;
      list
        ..add(left)
        ..add(o.dy + y * s)
        ..add(right)
        ..add(o.dy + y * s);
    }
    canvas.drawRawPoints(
      ui.PointMode.lines,
      Float32List.fromList(thin),
      Paint()
        ..color = const Color(0x55000000)
        ..strokeWidth = 0.6,
    );
    canvas.drawRawPoints(
      ui.PointMode.lines,
      Float32List.fromList(bold),
      Paint()
        ..color = const Color(0xAA000000)
        ..strokeWidth = 1.6,
    );
  }

  static int _contrast(int rgb) {
    final r = (rgb >> 16) & 0xFF, g = (rgb >> 8) & 0xFF, b = rgb & 0xFF;
    final l = 0.299 * r + 0.587 * g + 0.114 * b;
    return l > 150 ? 0xFF111111 : 0xFFFFFFFF;
  }

  @override
  bool shouldRepaint(covariant _PatternPainter old) =>
      old.data != data ||
      old.mode != mode ||
      old.darkFabric != darkFabric ||
      old.colorImage != colorImage ||
      old.photoImage != photoImage ||
      old.overlayImage != overlayImage ||
      old.atlas != atlas ||
      old.workBg != workBg;
}
