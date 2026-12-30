import 'dart:async';
import 'dart:typed_data';

import '../adapters/video/video_adapter.dart';
import '../adapters/video/video_encoder.dart';
import '../domain/progress_film.dart';
import '../renderer/film_canvas.dart';
import '../renderer/film_renderer.dart';

/// İlerleme videosunu MP4 dosyasına çevirir. [cancelled] true olursa null döner; vazgeçince ve hatada kodlayıcı bırakılır.
Future<Uint8List?> exportFilm(
  FilmRenderer renderer, {
  required VideoAdapter video,
  required int seconds,
  required void Function(double fraction) onProgress,
  required bool Function() cancelled,
}) async {
  final layout = renderer.layout, frames = ProgressFilm.framesFor(seconds);
  final VideoEncoder encoder = await video.open(width: layout.width, height: layout.height, fps: ProgressFilm.fps);
  try {
    await renderer.show(0);
    final frame = I420Frame(layout.width, layout.height)..update(renderer.rgba, (left: 0, top: 0, right: layout.width, bottom: layout.height));
    final slice = Stopwatch()..start();
    for (var f = 0; f < frames; f++) {
      if (cancelled()) {
        await encoder.cancel();
        return null;
      }
      await renderer.show(renderer.film.shownAt(f, frames), changed: (r) => frame.update(renderer.rgba, r));
      await encoder.add(frame.bytes);
      // Web'de iş arayüzle aynı iş parçacığındadır; ilerleme çubuğu ve "Vazgeç" arada çalışabilsin.
      if (slice.elapsedMilliseconds > 16) {
        onProgress((f + 1) / frames);
        await Future<void>.delayed(Duration.zero);
        slice.reset();
      }
    }
    return await encoder.finish();
  } catch (_) {
    await encoder.cancel().catchError((Object _) {}); // asıl hata bildirilir
    rethrow;
  }
}
