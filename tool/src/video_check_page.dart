// web_video_check.dart'ın tarayıcıda çalışan kısmı: uygulamanın kare, kodlayıcı ve MP4 koduyla kısa bir video üretir
// (ya da cihazda üretilmiş olanı alır), oynatıcıda açar ve gördüğü kareleri çizilmesi gerekenle karşılaştırır.
import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:kanavella/adapters/video/video_adapter.dart';
import 'package:kanavella/domain/grid.dart';
import 'package:kanavella/domain/progress_film.dart';
import 'package:kanavella/domain/stitch_order.dart';
import 'package:kanavella/renderer/film_canvas.dart';
import 'package:web/web.dart' as web;

const _colors = [0xC0392B, 0x2E86C1, 0xF7DC6F, 0x1E8449, 0xFDFEFE];

void main() => globalContext['kanavellaVideo'] = _run(web.window.location.search).then((r) => jsonEncode(r).toJS).toJS;

/// [query] boşsa video burada üretilir; `?ad:kare,kare;ad:…` ise film/ altındaki dosyalar açılır.
Future<Map<String, Object?>> _run(String query) async {
  if (query.isNotEmpty) {
    return {
      'videos': [for (final v in Uri.decodeComponent(query.substring(1)).split(';')) await _made(v.split(':'))],
    };
  }
  const video = VideoAdapter();
  if (!await video.available()) return {'error': 'bu tarayıcı H.264 vermiyor'};
  return {
    'videos': [
      for (final tall in [false, true]) await _check(video, tall),
    ],
  };
}

/// Ortası boş olmayan, kenarları boş bir desen; satır satır, her satır ayrı günde işlenmiş.
({PatternGrid grid, ProgressFilm film}) _pattern() {
  final g = PatternGrid(48, 36);
  final done = BitMask(g.length), order = StitchOrder(g.length);
  for (var i = 0; i < g.length; i++) {
    final x = i % 48 - 24, y = i ~/ 48 - 18;
    if (x * x + y * y > 330) continue;
    g.cells[i] = ((x + 24) ~/ 8 + (y + 18) ~/ 6) % _colors.length;
    done[i] = true;
    order.mark([i], DateTime(2027, 1, 19 + y));
  }
  return (grid: g, film: ProgressFilm(grid: g, progress: done, order: order));
}

/// Uygulamanın çizimine benzeyen katman: kumaş ve iki çapraz iplik.
Uint8List _layer(FilmLayout l, PatternGrid g, {required bool stitches}) {
  final ctx = _context(l.width, l.height)
    ..fillStyle = '#F3EFE6'.toJS
    ..fillRect(0, 0, l.width, l.height)
    ..lineCap = 'round'
    ..lineWidth = l.cell * 0.32;
  void line(double x0, double y0, double x1, double y1, int rgb, double light) {
    String part(int shift) => ((rgb >> shift & 255) * light).round().toRadixString(16).padLeft(2, '0');
    ctx
      ..strokeStyle = '#${part(16)}${part(8)}${part(0)}'.toJS
      ..beginPath()
      ..moveTo(x0, y0)
      ..lineTo(x1, y1)
      ..stroke();
  }

  for (var i = 0; stitches && i < g.length; i++) {
    if (g.cells[i] == kEmptyCell) continue;
    final r = l.rectOf(i), m = l.cell * 0.2, rgb = _colors[g.cells[i]];
    line(r.left + m, r.top + m, r.right - m, r.bottom - m, rgb, 0.85);
    line(r.left + m, r.bottom - m, r.right - m, r.top + m, rgb, 1);
  }
  return ctx.getImageData(0, 0, l.width, l.height).data.toDart.buffer.asUint8List();
}

web.CanvasRenderingContext2D _context(int w, int h) =>
    (web.HTMLCanvasElement()
              ..width = w
              ..height = h)
            .getContext('2d', {'willReadFrequently': true}.jsify())!
        as web.CanvasRenderingContext2D;

Future<Map<String, Object?>> _check(VideoAdapter video, bool tall) async {
  final (:grid, :film) = _pattern();
  final (w, h) = ProgressFilm.sizeFor(tall: tall, full: tall);
  final l = FilmLayout(cols: grid.width, rows: grid.height, width: w, height: h);
  final canvas = FilmCanvas(layout: l, film: film, empty: _layer(l, grid, stitches: false), full: _layer(l, grid, stitches: true));
  final frame = I420Frame(w, h)..update(canvas.rgba, (left: 0, top: 0, right: w, bottom: h));
  final frames = ProgressFilm.framesFor(ProgressFilm.sampleSeconds);

  final watch = Stopwatch()..start();
  final encoder = await video.open(width: w, height: h, fps: ProgressFilm.fps);
  for (var f = 0; f < frames; f++) {
    canvas.show(film.shownAt(f, frames), changed: (r) => frame.update(canvas.rgba, r));
    await encoder.add(frame.bytes);
  }
  final file = await encoder.finish();
  watch.stop();
  final looks = await _play(file, w, h, [3, frames ~/ 3, frames ~/ 2, frames - 5], (f) async {
    canvas.show(film.shownAt(f, frames));
    return canvas.rgba;
  });
  return {...looks, 'ms': watch.elapsedMilliseconds, 'file': base64Encode(file)};
}

Future<Map<String, Object?>> _made(List<String> item) async {
  final [name, list] = item;
  final [w, h] = [for (final n in name.split('x')) int.parse(n)];
  final file = await (await web.window.fetch('film/$name.mp4'.toJS).toDart).arrayBuffer().toDart;
  return _play(file.toDart.asUint8List(), w, h, [for (final f in list.split(',')) int.parse(f)], (f) async {
    final image = web.HTMLImageElement()..src = 'film/$name-$f.png';
    await image.decode().toDart;
    final ctx = _context(w, h)..drawImage(image, 0, 0);
    return ctx.getImageData(0, 0, w, h).data.toDart.buffer.asUint8List();
  });
}

/// Dosyayı oynatıcıda açar; [at] karelerini [wanted] ile karşılaştırır.
Future<Map<String, Object?>> _play(Uint8List file, int w, int h, List<int> at, Future<Uint8List> Function(int frame) wanted) async {
  final player = web.HTMLVideoElement()..muted = true;
  Future<void> after(String event, void Function() start) {
    final ready = Completer<void>();
    void ok(web.Event _) => ready.isCompleted ? null : ready.complete();
    void fail(web.Event _) => ready.isCompleted ? null : ready.completeError('oynatılamadı: ${player.error?.message}');
    player
      ..addEventListener(event, ok.toJS, web.AddEventListenerOptions(once: true))
      ..addEventListener('error', fail.toJS, web.AddEventListenerOptions(once: true));
    start();
    return ready.future.timeout(const Duration(seconds: 20));
  }

  final url = web.URL.createObjectURL(web.Blob([file.toJS].toJS, web.BlobPropertyBag(type: 'video/mp4')));
  await after('loadeddata', () => player.src = url);
  final ctx = _context(w, h);
  final looks = <Map<String, Object?>>[];
  for (final f in at) {
    await after('seeked', () => player.currentTime = (f + 0.5) / ProgressFilm.fps);
    var seen = Uint8ClampedList(4);
    // Yoğun makinede "seeked" karenin kendisinden önce gelebilir; o zaman hiçbir şey çizilmez, tuval saydam kalır.
    for (var i = 0; seen[3] == 0 && i < 50; i++) {
      if (i > 0) await Future<void>.delayed(const Duration(milliseconds: 100));
      ctx
        ..clearRect(0, 0, w, h)
        ..drawImage(player, 0, 0);
      seen = ctx.getImageData(0, 0, w, h).data.toDart;
    }
    if (seen[3] == 0) throw StateError('kare $f oynatıcıda görünmedi');
    final want = await wanted(f);
    // Ortalama fark ve 8 × 8'lik bir blokta görülen en büyük ortalama kayma (yanlış yer ya da yanlış renk).
    var sum = 0, worst = 0.0;
    for (var by = 0; by + 8 <= h; by += 8) {
      for (var bx = 0; bx + 8 <= w; bx += 8) {
        final block = [0, 0, 0];
        for (var k = 0; k < 64; k++) {
          final at = ((by + (k >> 3)) * w + bx + (k & 7)) * 4;
          for (var c = 0; c < 3; c++) {
            final d = seen[at + c] - want[at + c];
            sum += d.abs();
            block[c] += d;
          }
        }
        for (final d in block) {
          if (d.abs() / 64 > worst) worst = d.abs() / 64;
        }
      }
    }
    looks.add({'frame': f, 'mean': sum / (w * h * 3), 'worst': worst, 'png': ctx.canvas.toDataURL('image/png').split(',').last});
  }
  web.URL.revokeObjectURL(url);
  return {
    'size': '$w×$h',
    'seen': '${player.videoWidth}×${player.videoHeight}',
    'seconds': player.duration,
    'bytes': file.length,
    'profile': file.sublist(_find(file, 'avcC') + 5, _find(file, 'avcC') + 8).map((b) => b.toRadixString(16).padLeft(2, '0')).join(),
    'looks': looks,
  };
}

int _find(Uint8List file, String type) {
  final want = ascii.encode(type);
  for (var i = 0; i + 4 <= file.length; i++) {
    if (file[i] == want[0] && file[i + 1] == want[1] && file[i + 2] == want[2] && file[i + 3] == want[3]) return i;
  }
  throw StateError('$type yok');
}
