import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../adapters/engine/engine_runner.dart';
import '../../app/project_controller.dart';
import '../../app/scope.dart';
import '../../domain/focus_region.dart';
import '../../domain/fabric.dart';
import '../../domain/frame_size.dart';
import '../../domain/math_util.dart';
import '../../domain/portrait.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../pattern_engine/image_input.dart';
import '../../pattern_engine/sampler.dart';
import '../../renderer/pattern_view.dart' show kFabricLight;
import '../widgets/common.dart';
import '../widgets/frame_size_dialog.dart';
import '../widgets/grid_preview.dart' show paintFocusFrame;
import '../widgets/portrait_paint.dart';
import 'portrait_screen.dart';
import 'setup_screen.dart';

class CropScreen extends StatefulWidget {
  const CropScreen({super.key, required this.bytes, required this.fileName, this.existing});
  final Uint8List bytes;
  final String fileName;

  /// Verilirse bu projenin kırpması değiştirilir; sonuç yeni revizyon olur.
  final ProjectController? existing;
  @override
  State<CropScreen> createState() => _CropScreenState();
}

const _aspects = <(String, double?)>[
  ('orig', null),
  ('1:1', 1),
  ('3:2', 3 / 2),
  ('2:3', 2 / 3),
  ('4:3', 4 / 3),
  ('3:4', 3 / 4),
  ('5:4', 5 / 4),
  ('4:5', 4 / 5),
];

/// Oran listeden değil, yazılan çerçeve ölçüsünden gelir.
const _frameAspect = -1;

class _CropScreenState extends State<CropScreen> {
  WorkingImage? _working;

  /// Bir kez hesaplanır: her sürükleme karesinde bütün pikselleri yeniden taramamak için.
  bool _hasAlpha = false;
  RgbaImage? _rotated;
  ui.Image? _display;
  Object? _error;
  int _turns = 0;
  int _aspectIndex = 0;

  /// Kullanıcının yazdığı çerçeve ölçüsü; başka oran seçilse de pencerede hatırlanır.
  FrameSize? _frameSize;

  /// Fotoğraf seçilen orana uymayınca: kırpmak yerine çevresine boşluk ekle.
  bool _pad = false;

  /// Boşluk eklerken fotoğraf, çerçeveye tam sığan boyunun en az bu kadarına küçülebilir.
  static const _padMinScale = 0.5;

  /// Çerçeve fotoğrafla aynı orandaysa sığdırınca hiç boşluk kalmaz; "boşluk ekle" yine de görünür bir pay bıraksın.
  static const _padSameRatioScale = 0.9;
  TransparentMode _transparent = TransparentMode.empty;
  int _bg = 0xFFFFFF;
  bool _keepFull = false;
  bool _busy = false;

  /// Odak bölgesi (kadraja göre 0–1): temizleme bu ilmekleri değiştirmez.
  bool _focusOn = false;
  bool _moveFocus = false;
  FocusRegion _focus = FocusRegion.initial;

  /// Portre şablonu: fotoğraf yalnız biçimin içini kaplar, dışı ve yazı şeridi örtülür.
  PortraitTemplate? _portrait;
  PortraitOverlay? _overlay;

  double _scale = 1;
  Offset _offset = Offset.zero;
  Size _view = Size.zero;
  double _gestureScale = 1;
  Offset _gestureFocal = Offset.zero;

  /// Mevcut projede ilk açılışta önceki kadraj geri yüklenir.
  CropSpec? _restore;

  @override
  void initState() {
    super.initState();
    final s = widget.existing?.rev.settings;
    if (s != null) {
      _restore = s.crop;
      _turns = s.crop?.quarterTurns ?? 0;
      _transparent = s.transparentMode;
      _bg = s.backgroundRgb;
      _focusOn = s.focus != null;
      _focus = s.focus ?? FocusRegion.initial;
      _portrait = s.portrait;
    }
    _load();
  }

  /// Önceki kadrajın oranı hazır oranlardan birine uyuyorsa onu seçer; uymuyorsa baştan sığdırılır.
  void _restoreAspect(RgbaImage r) {
    final c = _restore;
    if (c == null) return;
    final a = (c.width * r.width) / (c.height * r.height);
    bool near(double x) => (a / x - 1).abs() < 0.02;
    final f = widget.existing?.rev.settings.frame;
    if (f != null) {
      // Başka bir fotoğraf seçildiyse kadraj baştan sığdırılır ama çerçevenin ölçüsü aynı kalır.
      _frameSize = f;
      _aspectIndex = _frameAspect;
      if (near(f.aspect)) {
        _pad = _hasSpace(c, f.aspect);
      } else {
        _restore = null;
      }
      return;
    }
    final idx = near(r.width / r.height) ? 0 : _aspects.indexWhere((e) => e.$2 != null && near(e.$2!));
    if (idx < 0) {
      _restore = null;
    } else {
      _aspectIndex = idx;
      _pad = _hasSpace(c, _aspect);
    }
  }

  /// Kadrajda boşluk eklenmiş mi? Şablonun örttüğü yerin fotoğrafsız kalması boşluk sayılmaz.
  bool _hasSpace(CropSpec c, double aspect) {
    final p = _portrait;
    if (p == null) return c.padded;
    final b = p.box(aspect);
    const e = 1e-3;
    return -c.left / c.width > b.left + e ||
        -c.top / c.height > b.top + e ||
        (1 - c.left) / c.width < b.left + b.width - e ||
        (1 - c.top) / c.height < b.top + b.height - e;
  }

  /// Ekran ölçüsü belli olunca önceki kadrajın konumunu ve yakınlaştırmasını kurar.
  void _restoreCrop() {
    final c = _restore!, r = _rotated!;
    _restore = null;
    final frame = _frame(_view);
    _scale = frame.width / (c.width * r.width);
    _offset = Offset(frame.left - c.left * r.width * _scale, frame.top - c.top * r.height * _scale);
  }

  Future<void> _load() async {
    try {
      // Boyut ve bellek tahmini tam çözmeden önce.
      probeImage(widget.bytes);
      final engine = AppScope.read(context).engine;
      final w = await engine.decodeWorking(widget.bytes);
      if (!mounted) return;
      _working = w;
      _hasAlpha = w.image.hasTransparency;
      await _applyRotation();
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _applyRotation() async {
    final w = _working!;
    final rot = rotateQuarter(w.image, _turns);
    final c = Completer<ui.Image>();
    ui.decodeImageFromPixels(rot.pixels, rot.width, rot.height, ui.PixelFormat.rgba8888, c.complete);
    final img = await c.future;
    if (!mounted) return img.dispose();
    setState(() {
      _display?.dispose();
      _display = img;
      _rotated = rot;
      _scale = 0; // yeniden sığdır
      _restoreAspect(rot);
    });
  }

  @override
  void dispose() {
    _display?.dispose();
    super.dispose();
  }

  double get _aspect {
    final a = _aspectIndex == _frameAspect ? _frameSize?.aspect : _aspects[_aspectIndex].$2;
    if (a != null) return a;
    final r = _rotated;
    return r == null ? 1 : r.width / r.height;
  }

  Rect _frame(Size view) {
    const m = 24.0;
    final aw = view.width - 2 * m, ah = view.height - 2 * m;
    var w = aw, h = aw / _aspect;
    if (h > ah) {
      h = ah;
      w = ah * _aspect;
    }
    return Rect.fromCenter(center: view.center(Offset.zero), width: w, height: h);
  }

  PortraitOverlay? get _portraitOverlay {
    final p = _portrait;
    if (p == null) return null;
    final old = _overlay;
    if (old != null && old.template == p && old.aspect == _aspect) return old;
    return _overlay = PortraitOverlay(p, _aspect);
  }

  /// Fotoğrafın yerleştiği alan: şablonda biçimin kutusu, yoksa bütün çerçeve.
  Rect _photoArea(Rect frame) => _portraitOverlay?.shapeRect(frame) ?? frame;

  /// Kırpmada fotoğraf çerçeveyi tam kaplar; boşluk eklemede tamamı çerçeveye sığar.
  double _fitScale(Rect frame) {
    final r = _rotated!;
    final x = frame.width / r.width, y = frame.height / r.height;
    return _pad ? math.min(x, y) : math.max(x, y);
  }

  double _minScale(Rect frame) => _fitScale(frame) * (_pad ? _padMinScale : 1);

  void _clamp(Rect frame) {
    final r = _rotated!;
    _scale = math.max(_scale, _minScale(frame));
    final w = r.width * _scale, h = r.height * _scale;
    // Çerçeveden küçük fotoğraf (boşluk ekleme) çerçevenin içinde kalır, büyük olan çerçeveyi kaplar.
    double axis(double v, double a, double b) => _pad ? clampSpan(v, math.min(a, b), math.max(a, b)) : clampSpan(v, a, b);
    _offset = Offset(axis(_offset.dx, frame.right - w, frame.left), axis(_offset.dy, frame.bottom - h, frame.top));
  }

  void _fit(Rect frame) {
    final r = _rotated!;
    final sameRatio = (r.width / r.height / (frame.width / frame.height) - 1).abs() < 0.02;
    _scale = _fitScale(frame) * (_pad && sameRatio ? _padSameRatioScale : 1);
    _offset = Offset(frame.center.dx - r.width * _scale / 2, frame.center.dy - r.height * _scale / 2);
  }

  CropSpec _cropSpec(Rect frame) {
    final r = _rotated!;
    final w = r.width * _scale, h = r.height * _scale;
    final left = (frame.left - _offset.dx) / w, top = (frame.top - _offset.dy) / h;
    final padded = CropSpec(quarterTurns: _turns, left: left, top: top, width: frame.width / w, height: frame.height / h);
    // Şablonda biçimin dışı fotoğrafsız kalabilir; orası zaten örtülür.
    if ((_pad || _portrait != null) && padded.padded) return padded;
    return CropSpec(quarterTurns: _turns, left: left.clamp(0, 1), top: top.clamp(0, 1), width: padded.width.clamp(0, 1), height: padded.height.clamp(0, 1));
  }

  Future<void> _pickFrame() async {
    final r = _rotated!;
    final f = await showFrameSizeDialog(context, initial: _frameSize, landscape: r.width > r.height);
    if (f == null || !mounted || (f == _frameSize && _aspectIndex == _frameAspect)) return;
    setState(() {
      _frameSize = f;
      _aspectIndex = _frameAspect;
      _scale = 0;
    });
  }

  Future<void> _pickPortrait() async {
    final choice = await Navigator.of(context).push<PortraitChoice>(
      MaterialPageRoute(
        builder: (_) => PortraitScreen(
          initial: _portrait,
          image: _display,
          aspect: _aspectIndex == 0 && _portrait == null ? null : _aspect,
          ground: _transparent == TransparentMode.fill ? _bg : null,
        ),
      ),
    );
    if (choice == null || !mounted) return;
    final old = _portrait, t = choice.template;
    if (t == old) return;
    setState(() {
      _portrait = t;
      if (old == null && _aspectIndex == 0) _aspectIndex = _aspects.indexWhere((e) => e.$2 == t!.suggestedAspect);
      // Yalnız yazı, süs veya renk değiştiyse fotoğrafın yeri korunur.
      if (old?.shape != t?.shape || old?.band != t?.band) _scale = 0;
    });
  }

  Future<void> _next() async {
    final l = context.l;
    final frame = _frame(_view);
    final crop = _cropSpec(frame);
    final app = AppScope.read(context);
    final name = _portrait?.name;
    setState(() => _busy = true);
    try {
      final NormalizedCrop norm = await app.engine.normalize(_working!.image, crop);
      Uint8List? full;
      if (_keepFull) {
        // Tam çözünürlüklü kopya da metadata'sız yeniden kodlanır (GPS taşınmaz).
        final fw = await app.engine.decodeWorking(widget.bytes);
        full = encodeNormalized(fw.image);
      }
      if (!mounted) return;
      final existing = widget.existing;
      final changed = await Navigator.of(context).push<bool>(
        MaterialPageRoute<bool>(
          builder: (_) => SetupScreen(
            existing: existing,
            initial: existing?.rev.settings,
            recropped: existing != null,
            source: norm.image,
            encodedSource: norm.encoded,
            fullSource: full,
            crop: crop,
            focus: _focusOn ? _focus : null,
            portrait: _portrait,
            frame: _aspectIndex == _frameAspect ? _frameSize : null,
            fitToFrame: true,
            transparentMode: _transparent,
            backgroundRgb: _bg,
            suggestedName: existing?.project.name ?? (name == null || name.isEmpty ? projectNameFromFile(widget.fileName, l.defaultProjectName) : name),
          ),
        ),
      );
      if (existing != null && changed == true && mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) showSnack(context, imageErrorText(l, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final err = _error;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.cropTitle),
        actions: [
          IconButton(
            tooltip: l.rotateLeft,
            icon: const Icon(Icons.rotate_left),
            onPressed: _rotated == null
                ? null
                : () => setState(() {
                    _turns = (_turns + 3) % 4;
                    _applyRotation();
                  }),
          ),
          IconButton(
            tooltip: l.rotateRight,
            icon: const Icon(Icons.rotate_right),
            onPressed: _rotated == null
                ? null
                : () => setState(() {
                    _turns = (_turns + 1) % 4;
                    _applyRotation();
                  }),
          ),
        ],
      ),
      body: err != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: NoticeBox(text: imageErrorText(l, err), icon: Icons.error_outline, warning: true),
              ),
            )
          : _display == null
          ? Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [const CircularProgressIndicator(), const SizedBox(height: 12), Text(l.readingPhoto)]),
            )
          : LayoutBuilder(
              builder: (context, c) {
                final controls = SingleChildScrollView(padding: const EdgeInsets.fromLTRB(12, 8, 12, 8), child: _controls(l));
                // Tablet ve geniş web: ayarlar solda, görsel sağda. Telefonda görsel üstte;
                // denetimler en fazla yarı yüksekliği alır ve kayar (küçük ekran, büyük yazı).
                if (isWide(context)) {
                  return Row(
                    children: [
                      SizedBox(width: 360, child: controls),
                      const VerticalDivider(width: 1),
                      Expanded(child: _cropArea(l)),
                    ],
                  );
                }
                return Column(
                  children: [
                    Expanded(child: _cropArea(l)),
                    ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: c.maxHeight * 0.5),
                      child: controls,
                    ),
                  ],
                );
              },
            ),
      bottomNavigationBar: _display == null || err != null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: FilledButton.icon(
                  onPressed: _busy ? null : _next,
                  icon: _busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.arrow_forward),
                  label: Text(l.next),
                ),
              ),
            ),
    );
  }

  bool get _editingFocus => _focusOn && _moveFocus;

  Widget _cropArea(AppLocalizations l) {
    return LayoutBuilder(
      builder: (context, c) {
        _view = Size(c.maxWidth, c.maxHeight);
        if (_restore != null) _restoreCrop();
        final frame = _frame(_view);
        final area = _photoArea(frame);
        if (_scale == 0) _fit(area);
        _clamp(area);
        final focusRect = _focusOn
            ? Rect.fromLTWH(
                frame.left + _focus.left * frame.width,
                frame.top + _focus.top * frame.height,
                _focus.width * frame.width,
                _focus.height * frame.height,
              )
            : null;
        return Semantics(
          label: _editingFocus ? l.focusHint : _hint(l),
          child: Listener(
            onPointerSignal: (e) {
              if (e is PointerScrollEvent) {
                setState(() {
                  final f = math.exp(-e.scrollDelta.dy / 400);
                  if (_editingFocus) {
                    _focus = _focus.scaled(f);
                    return;
                  }
                  final ns = _scale * f;
                  _offset = e.localPosition - (e.localPosition - _offset) * (ns / _scale);
                  _scale = ns;
                });
              }
            },
            child: GestureDetector(
              onScaleStart: (d) {
                _gestureScale = 1;
                _gestureFocal = d.localFocalPoint;
              },
              onScaleUpdate: (d) => setState(() {
                final k = d.scale / _gestureScale;
                if (_editingFocus) {
                  // Tek parmak odak çerçevesini taşır, iki parmak boyutlandırır; fotoğraf yerinde kalır.
                  final delta = d.localFocalPoint - _gestureFocal;
                  _focus = _focus.moved(delta.dx / frame.width, delta.dy / frame.height).scaled(k);
                } else {
                  final ns = _scale * k;
                  _offset = d.localFocalPoint - (_gestureFocal - _offset) * (ns / _scale);
                  _scale = ns;
                }
                _gestureScale = d.scale;
                _gestureFocal = d.localFocalPoint;
              }),
              child: CustomPaint(
                size: _view,
                painter: _CropPainter(
                  _display!,
                  _offset,
                  _scale,
                  frame,
                  Theme.of(context).brightness == Brightness.dark,
                  focusRect,
                  _transparent == TransparentMode.fill ? _bg : null,
                  _portraitOverlay,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  String _hint(AppLocalizations l) => _portrait != null ? l.portraitCropHint : (_pad ? l.padHint : l.cropHint);

  Widget _controls(AppLocalizations l) {
    final pro = AppScope.of(context).limits.protectMask;
    return SafeArea(
      top: false,
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_working?.assumedSrgb ?? false) ...[NoticeBox(text: l.colorProfileAssumed), const SizedBox(height: 8)],
          Text(_hint(l), style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < _aspects.length; i++) ...[
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(i == 0 ? l.aspectFree : _aspects[i].$1),
                      selected: _aspectIndex == i,
                      onSelected: (_) => setState(() {
                        _aspectIndex = i;
                        _scale = 0;
                      }),
                    ),
                  ),
                  if (i == 0) Padding(padding: const EdgeInsets.only(right: 6), child: _frameChip(l)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final pad in const [false, true])
                ChoiceChip(
                  avatar: Icon(pad ? Icons.fit_screen : Icons.crop, size: 18),
                  showCheckmark: false,
                  label: Text(pad ? l.padAdd : l.cropTitle),
                  selected: _pad == pad,
                  onSelected: (_) => setState(() {
                    if (_pad != pad) _scale = 0;
                    _pad = pad;
                  }),
                ),
            ],
          ),
          if (_hasAlpha || _pad || _portrait != null) ...[
            const SizedBox(height: 6),
            Text(_portrait != null ? l.portraitOutside : (_hasAlpha ? l.transparentAreas : l.paddedAreas)),
            Wrap(
              spacing: 6,
              children: [
                ChoiceChip(
                  label: Text(l.transparentEmpty),
                  selected: _transparent == TransparentMode.empty,
                  onSelected: (_) => setState(() => _transparent = TransparentMode.empty),
                ),
                ChoiceChip(
                  label: Text(l.transparentFill),
                  selected: _transparent == TransparentMode.fill,
                  onSelected: (_) => setState(() => _transparent = TransparentMode.fill),
                ),
                if (_transparent == TransparentMode.fill)
                  for (final c in const [0xFFFFFF, 0xFFF8F0, 0xEAA5B5, 0x1B1B1B])
                    ChoiceChip(
                      label: ColorBox(rgb: c, size: 18),
                      selected: _bg == c,
                      onSelected: (_) => setState(() => _bg = c),
                    ),
              ],
            ),
          ],
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ChoiceChip(
                avatar: PortraitShapeIcon(_portrait?.shape ?? PortraitShape.oval),
                avatarBoxConstraints: const BoxConstraints(maxWidth: 24, maxHeight: 24),
                showCheckmark: false,
                label: Text(_portrait == null ? l.portraitTitle : l.portraitActive(portraitShapeName(l, _portrait!.shape)), softWrap: true, maxLines: 3),
                tooltip: _portrait == null ? null : l.portraitTitle,
                selected: _portrait != null,
                onSelected: (_) => _pickPortrait(),
              ),
              FilterChip(
                avatar: const Icon(Icons.center_focus_strong, size: 18),
                showCheckmark: false,
                label: Text(pro ? l.focusProtect : '${l.focusProtect} · Pro'),
                selected: _focusOn,
                onSelected: (v) => setState(() {
                  _focusOn = v;
                  _moveFocus = v;
                }),
              ),
              if (_focusOn) ...[
                ChoiceChip(
                  avatar: const Icon(Icons.open_with, size: 18),
                  label: Text(l.moveImage),
                  selected: !_moveFocus,
                  onSelected: (_) => setState(() => _moveFocus = false),
                ),
                ChoiceChip(
                  avatar: const Icon(Icons.crop_free, size: 18),
                  label: Text(l.moveFocus),
                  selected: _moveFocus,
                  onSelected: (_) => setState(() => _moveFocus = true),
                ),
              ],
            ],
          ),
          if (_focusOn) ...[const SizedBox(height: 4), Text(l.focusHint, style: Theme.of(context).textTheme.bodySmall)],
          if (widget.existing == null)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _keepFull,
              onChanged: (v) => setState(() => _keepFull = v),
              title: Text(l.keepFullSource),
              subtitle: Text(l.keepFullSourceHint),
            ),
        ],
      ),
    );
  }

  /// Her dokunuş pencereyi açar: ölçü hem ilk kez yazılır hem sonradan değiştirilir.
  Widget _frameChip(AppLocalizations l) {
    final f = _frameSize;
    final unit = AppScope.of(context).unit;
    String side(double cm) => fmtInput(context, FabricCalc.toUnit(cm, unit));
    return ChoiceChip(
      avatar: const Icon(Icons.aspect_ratio, size: 18),
      showCheckmark: false,
      label: Text(f == null ? l.frameSize : '${side(f.widthCm)} × ${side(f.heightCm)} ${unitLabel(l, unit)}'),
      tooltip: f == null ? null : l.frameSize,
      selected: _aspectIndex == _frameAspect,
      onSelected: (_) => _pickFrame(),
    );
  }
}

class _CropPainter extends CustomPainter {
  _CropPainter(this.image, this.offset, this.scale, this.frame, this.dark, this.focus, this.fill, this.portrait);
  final ui.Image image;
  final Offset offset;
  final double scale;
  final Rect? focus;
  final Rect frame;
  final bool dark;

  /// Boş ve saydam yerlerin rengi; null ise işlenmeden kalır ve kumaş olarak görünür.
  final int? fill;
  final PortraitOverlay? portrait;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = dark ? const Color(0xFF1A1A1A) : const Color(0xFFE9E7E4));
    _paintEmpty(canvas);
    final dst = Rect.fromLTWH(offset.dx, offset.dy, image.width * scale, image.height * scale);
    canvas.drawImageRect(image, Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()), dst, Paint()..filterQuality = FilterQuality.medium);
    // Örtünün altındaki fotoğraf hafifçe görünür: yerleştirirken nerenin dışarıda kaldığı anlaşılır.
    portrait?.paint(canvas, frame, (fill == null ? kFabricLight : Color(0xFF000000 | fill!)).withValues(alpha: 0.86));
    final dim = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRect(frame);
    canvas.drawPath(dim, Paint()..color = const Color(0x99000000));
    canvas.drawRect(
      frame,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0xFFFFFFFF),
    );
    final thirds = Paint()
      ..color = const Color(0x66FFFFFF)
      ..strokeWidth = 1;
    for (var k = 1; k < 3; k++) {
      final x = frame.left + frame.width * k / 3, y = frame.top + frame.height * k / 3;
      canvas.drawLine(Offset(x, frame.top), Offset(x, frame.bottom), thirds);
      canvas.drawLine(Offset(frame.left, y), Offset(frame.right, y), thirds);
    }
    final f = focus;
    if (f != null) paintFocusFrame(canvas, f);
  }

  /// Fotoğrafın örtmediği yer sonuçta nasıl duracaksa öyle: dolgu rengi ya da delikli kumaş.
  void _paintEmpty(Canvas canvas) {
    final c = fill;
    canvas.drawRect(frame, Paint()..color = c == null ? kFabricLight : Color(0xFF000000 | c));
    if (c != null) return;
    const step = 9.0;
    final holes = <Offset>[
      for (var y = frame.top + step / 2; y < frame.bottom; y += step)
        for (var x = frame.left + step / 2; x < frame.right; x += step) Offset(x, y),
    ];
    canvas.drawPoints(
      ui.PointMode.points,
      holes,
      Paint()
        ..color = const Color(0xFFCDC4B4)
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _CropPainter old) =>
      old.image != image ||
      old.offset != offset ||
      old.scale != scale ||
      old.frame != frame ||
      old.dark != dark ||
      old.focus != focus ||
      old.fill != fill ||
      old.portrait != portrait;
}

/// Dosya adından önerilen proje adı. Android fotoğraf seçicisi ve image_picker
/// çoğu zaman anlamsız adlar verir ("1000000018", "image_picker_…", UUID);
/// bunlar yerine varsayılan ad kullanılır. Kullanıcı adı kurulumda değiştirebilir.
String projectNameFromFile(String file, String fallback) {
  final base = file.split(RegExp(r'[\\/]')).last;
  final dot = base.lastIndexOf('.');
  final n = (dot > 0 ? base.substring(0, dot) : base).trim();
  if (n.isEmpty) return fallback;
  final lower = n.toLowerCase();
  final meaningless =
      RegExp(r'^\d+$').hasMatch(n) ||
      RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}').hasMatch(lower) ||
      lower.startsWith('image_picker') ||
      lower.startsWith('scaled_');
  return meaningless ? fallback : n;
}
