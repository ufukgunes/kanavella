import 'dart:async';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../app/scope.dart';
import '../../domain/progress_film.dart';
import '../../renderer/film_renderer.dart';
import '../../renderer/pattern_view.dart';

/// İlerleme videosunu uygulama içinde oynatır ve sardırır. Kareler dosyadakilerle aynıdır; kodlayıcı gerektirmez.
class FilmPlayer extends StatefulWidget {
  const FilmPlayer({
    super.key,
    required this.data,
    required this.film,
    required this.seconds,
    required this.tall,
    required this.caption,
    required this.showCaption,
    this.maxHeight,
    this.paused = false,
  });

  final PatternPaintData data;
  final ProgressFilm film;
  final int seconds;
  final bool tall;

  /// O an görünen ilmek sayısına göre tarih ve yüzde. Yazı kapalıyken de ekran okuyucu sürgüde bunu okur.
  final String Function(int shown) caption;
  final bool showCaption;

  /// Görüntünün en büyük yüksekliği; verilmezse kalan yeri doldurur.
  final double? maxHeight;

  /// Dosya hazırlanırken oynatma durur; işlemci kodlamaya kalır.
  final bool paused;

  @override
  State<FilmPlayer> createState() => _FilmPlayerState();
}

class _FilmPlayerState extends State<FilmPlayer> with SingleTickerProviderStateMixin {
  // "Hareketi azalt" açıkken kendiliğinden başlamaz; kullanıcı oynatınca yine gerçek hızında oynar.
  late final AnimationController _at = AnimationController(
    vsync: this,
    duration: Duration(seconds: widget.seconds),
    animationBehavior: AnimationBehavior.preserve,
  );
  bool _started = false;
  bool _resume = false;
  FilmRenderer? _renderer;
  Object? _wanted;
  ui.Image? _image;

  /// [_image]'da görünen ilmek sayısı; yeni çizici gelince -1.
  int _shown = -1;
  bool _drawing = false;

  int _shownAt(double value) {
    final frames = ProgressFilm.framesFor(widget.seconds);
    return widget.film.shownAt((value * (frames - 1)).round(), frames);
  }

  @override
  void initState() {
    super.initState();
    _at
      ..addListener(_draw)
      ..addStatusListener((_) => setState(() {}));
    _prepare();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _restart();
  }

  @override
  void didUpdateWidget(covariant FilmPlayer old) {
    super.didUpdateWidget(old);
    if (old.tall != widget.tall || old.showCaption != widget.showCaption) _prepare();
    if (old.seconds != widget.seconds) {
      _at.duration = Duration(seconds: widget.seconds);
      _restart();
    }
    if (widget.paused) _at.stop();
  }

  @override
  void dispose() {
    _at.dispose();
    _image?.dispose();
    super.dispose();
  }

  /// Baştan oynatır; "Hareketi azalt" açıksa varılan yeri durağan gösterir.
  void _restart() => MediaQuery.disableAnimationsOf(context) ? _at.value = 1 : _at.forward(from: 0);

  void _toggle() {
    _at.isAnimating ? _at.stop() : _at.forward(from: _at.value == 1 ? 0 : null);
    setState(() {}); // durdurma dinleyicilere bildirilmez
  }

  Future<void> _prepare() async {
    final wanted = _wanted = Object();
    final (w, h) = ProgressFilm.sizeFor(tall: widget.tall, full: false);
    final r = await FilmRenderer.create(widget.data, widget.film, width: w, height: h, caption: widget.showCaption ? widget.caption : null);
    if (!mounted || wanted != _wanted) return;
    _renderer = r;
    _shown = -1;
    await _draw();
  }

  /// Aynı anda tek kare hazırlanır. O sırada konum ilerlediyse aradaki kareler atlanır, en son konum çizilir.
  Future<void> _draw() async {
    if (_drawing) return;
    _drawing = true;
    try {
      for (var r = _renderer; r != null && mounted; r = _renderer) {
        final count = _shownAt(_at.value);
        if (count == _shown) break;
        await r.show(count);
        final done = Completer<ui.Image>();
        ui.decodeImageFromPixels(r.rgba, r.layout.width, r.layout.height, ui.PixelFormat.rgba8888, done.complete);
        final image = await done.future;
        if (!mounted || !identical(r, _renderer)) {
          image.dispose();
          continue;
        }
        setState(() {
          _image?.dispose();
          _image = image;
          _shown = count;
        });
      }
    } finally {
      _drawing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final image = _image, playing = _at.isAnimating;
    // Biçim değişince yeni kare hazır olana kadar eskisi kendi oranında durur; görüntü yırtılmaz.
    final (w, h) = image == null ? ProgressFilm.sizeFor(tall: widget.tall, full: false) : (image.width, image.height);
    final picture = Center(
      heightFactor: 1,
      child: AspectRatio(
        aspectRatio: w / h,
        child: Semantics(
          image: true,
          label: l.filmTitle,
          child: GestureDetector(
            excludeFromSemantics: true,
            onTap: widget.paused ? null : _toggle,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: ColoredBox(
                color: kFabricLight,
                child: RawImage(image: image, fit: BoxFit.fill, filterQuality: FilterQuality.medium),
              ),
            ),
          ),
        ),
      ),
    );
    return Column(
      children: [
        if (widget.maxHeight case final max?)
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: max),
            child: picture,
          )
        else
          Expanded(child: picture),
        const SizedBox(height: 8),
        Row(
          children: [
            IconButton.filledTonal(
              tooltip: playing
                  ? l.filmPause
                  : _at.value == 1
                  ? l.filmReplay
                  : l.filmPlay,
              icon: Icon(
                playing
                    ? Icons.pause
                    : _at.value == 1
                    ? Icons.replay
                    : Icons.play_arrow,
              ),
              onPressed: widget.paused ? null : _toggle,
            ),
            Expanded(
              child: MergeSemantics(
                child: Semantics(
                  label: l.filmPosition,
                  child: AnimatedBuilder(
                    animation: _at,
                    builder: (_, _) => Slider(
                      value: _at.value,
                      semanticFormatterCallback: (v) => widget.caption(_shownAt(v)),
                      onChangeStart: (_) => _resume = playing,
                      onChanged: widget.paused ? null : (v) => _at.value = v,
                      onChangeEnd: (_) {
                        if (_resume) _at.forward();
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
