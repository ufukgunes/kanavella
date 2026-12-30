// İlerleme videosunu cihazın kendi kodlayıcısıyla üretir: Android MediaCodec, iOS AVAssetWriter (şartname §13 E21, K34).
//
// Çalıştırma (bağlı cihaz, öykünücü veya simülatör):
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/film_device_test.dart -d <cihaz>
// Videolar ve dört andaki olması gereken kareler build/film/ altına yazılır. Bilgisayarda Chrome'da açıp karşılaştırmak için:
//   dart run tool/web_video_check.dart --dir=build/film
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:kanavella/adapters/video/platform_encoder_io.dart';
import 'package:kanavella/adapters/video/video_adapter.dart';
import 'package:kanavella/app/film_export.dart';
import 'package:kanavella/domain/grid.dart';
import 'package:kanavella/domain/progress_film.dart';
import 'package:kanavella/domain/stitch_order.dart';
import 'package:kanavella/pattern_engine/image_input.dart';
import 'package:kanavella/pattern_engine/sampler.dart';
import 'package:kanavella/renderer/film_renderer.dart';
import 'package:kanavella/renderer/pattern_view.dart';
import 'package:path_provider/path_provider.dart';

const _colors = [0xC0392B, 0x2E86C1, 0xF7DC6F, 0x1E8449, 0xFDFEFE];

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('İlerleme videosu cihazın kodlayıcısıyla üretilir', (tester) async {
    const video = VideoAdapter();
    expect(await video.available(), isTrue);

    // Ortası dolu, kenarları boş desen; her satır ayrı günde işlenmiş.
    final grid = PatternGrid(48, 36), done = BitMask(48 * 36), order = StitchOrder(48 * 36);
    for (var i = 0; i < grid.length; i++) {
      final x = i % 48 - 24, y = i ~/ 48 - 18;
      if (x * x + y * y > 330) continue;
      grid.cells[i] = ((x + 24) ~/ 8 + (y + 18) ~/ 6) % _colors.length;
      done[i] = true;
      order.mark([i], DateTime(2027, 1, 19 + y));
    }
    final film = ProgressFilm(grid: grid, progress: done, order: order);
    final data = PatternPaintData(grid: grid, colors: _colors, symbols: const [], gridVersion: 0);
    final frames = ProgressFilm.framesFor(ProgressFilm.sampleSeconds);

    final files = <String, String>{}, report = <String, Object?>{'platform': '${Platform.operatingSystem} ${Platform.operatingSystemVersion}'};
    Future<FilmRenderer> renderer(bool tall) {
      final (w, h) = ProgressFilm.sizeFor(tall: tall, full: tall);
      return FilmRenderer.create(data, film, width: w, height: h, caption: (n) => '${film.dayAt(n)!.day} · ${film.percentAt(n)}%');
    }

    Future<void> make(bool tall) async {
      final r = await renderer(tall), l = r.layout, name = '${l.width}x${l.height}';
      final watch = Stopwatch()..start();
      final file = await exportFilm(r, video: video, seconds: ProgressFilm.sampleSeconds, onProgress: (_) {}, cancelled: () => false);
      report[name] = '${file!.length ~/ 1024} KB, ${watch.elapsedMilliseconds} ms';
      expect(ascii.decode(file.sublist(4, 8)), 'ftyp');
      files['film/$name.mp4'] = base64Encode(file);
      for (final f in [3, frames ~/ 3, frames ~/ 2, frames - 5]) {
        await r.show(film.shownAt(f, frames));
        files['film/$name-$f.png'] = base64Encode(encodePngRgba(RgbaImage(l.width, l.height, Uint8List.fromList(r.rgba))));
      }
    }

    // Kodlayıcının geçici dosyası Android'de önbellek, iOS'ta tmp klasöründedir.
    final caches = {Directory.systemTemp.path, (await getTemporaryDirectory()).path};
    List<String> temporary() => [
      for (final d in caches)
        for (final f in Directory(d).listSync())
          if (f.path.contains('kanavella-film')) f.path,
    ];

    await make(false);

    // Yarıda bırakılan ve hata veren iş sonrakini engellemez.
    var calls = 0;
    expect(await exportFilm(await renderer(false), video: video, seconds: 6, onProgress: (_) {}, cancelled: () => ++calls > 20), isNull);
    final broken = await video.open(width: 720, height: 720, fps: ProgressFilm.fps);
    report['açıkken geçici dosya'] = temporary().length;
    if (Platform.isAndroid) expect(temporary(), hasLength(1), reason: 'denetim doğru klasöre bakıyor');
    await expectLater(broken.add(Uint8List(10)), throwsA(isA<PlatformException>()));
    await expectLater(kVideoChannel.invokeMethod<void>('finish'), throwsA(isA<PlatformException>()));

    await make(true);
    expect(temporary(), isEmpty, reason: 'geride geçici dosya kalmaz');

    // ignore: avoid_print
    print('FILMDEVICE $report');
    binding.reportData = {...report, 'files': files};
  });
}
