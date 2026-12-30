import 'dart:typed_data';

import '../domain/progress_film.dart';
import 'film_canvas.dart';
import 'pattern_view.dart';

/// İlerleme videosunun karelerini hazırlar. Önizleme ve dosya aynı karelerden oluşur, yalnız boyutları farklıdır.
class FilmRenderer {
  FilmRenderer._(this._canvas, this._caption);

  /// [caption]: o an görünen ilmek sayısına göre alttaki yazı; verilmezse yazı şeridi olmaz.
  static Future<FilmRenderer> create(
    PatternPaintData data,
    ProgressFilm film, {
    required int width,
    required int height,
    String Function(int shown)? caption,
  }) async {
    final layout = FilmLayout(cols: data.grid.width, rows: data.grid.height, width: width, height: height, caption: caption != null);
    final layers = await renderFilmLayers(data, layout);
    final r = FilmRenderer._(FilmCanvas(layout: layout, film: film, empty: layers.empty, full: layers.full), caption);
    await r.show(0);
    return r;
  }

  final FilmCanvas _canvas;
  final String Function(int shown)? _caption;
  String? _text;

  ProgressFilm get film => _canvas.film;
  FilmLayout get layout => _canvas.layout;
  Uint8List get rgba => _canvas.rgba;

  /// İlk [count] ilmeği gösterir; yazı yalnız değişince yeniden çizilir. Değişen yerler [changed] ile bildirilir.
  Future<void> show(int count, {void Function(PixelRect r)? changed}) async {
    _canvas.show(count, changed: changed);
    final text = _caption?.call(count);
    if (text == null || text == _text) return;
    _text = text;
    _canvas.paste(await renderFilmCaption(layout, text), layout.caption);
    changed?.call(layout.caption);
  }
}
