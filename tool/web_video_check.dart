// İlerleme videosunun web yolu (şartname §13 E21, K34): tarayıcının kodlayıcısı ve uygulamanın MP4 paketi.
//
//   dart run tool/web_video_check.dart [--chrome=<chrome.exe>] [--out=<klasör>] [--dir=<klasör>]
//
// Uygulamanın kare hazırlama, kodlama ve paketleme koduyla iki kısa video üretir, Chrome'da oynatır; boyutu, süreyi ve
// dört andaki kareyi çizilmesi gerekenle karşılaştırır. Videolar ve kareler <klasör>'e yazılır. --dir verilirse video
// üretmez; integration_test/film_device_test.dart'ın telefonda ürettiği videoları aynı ölçüyle denetler.
import 'dart:convert';
import 'dart:io';

import 'package:kanavella/domain/progress_film.dart';

import 'src/headless_chrome.dart';

Future<void> main(List<String> args) async {
  final out = Directory(option(args, 'out', '${Directory.systemTemp.path}/kanavella_video'))..createSync(recursive: true);
  final site = Directory.systemTemp.createTempSync('kanavella_page_');
  final failures = <String>[];
  try {
    final built = await Process.run(Platform.resolvedExecutable, ['compile', 'js', '-O1', '-o', '${site.path}/page.js', 'tool/src/video_check_page.dart']);
    if (built.exitCode != 0) throw StateError('Sayfa derlenemedi: ${built.stdout}${built.stderr}');
    File('${site.path}/index.html').writeAsStringSync('<!doctype html><meta charset="utf-8"><script src="page.js"></script>');
    final made = option(args, 'dir', ''), query = made.isEmpty ? '' : _copyFilms(Directory(made), Directory('${site.path}/film'));
    final server = await serve(site);
    final chrome = await HeadlessChrome.start(args);
    try {
      await chrome.page.send('Page.enable');
      await chrome.page.send('Page.navigate', {'url': 'http://127.0.0.1:${server.port}/$query'});
      Object? raw;
      for (var i = 0; raw is! String && i < 40; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 250));
        raw = await chrome.page.eval('window.kanavellaVideo && window.kanavellaVideo.catch((e) => JSON.stringify({error: String(e)}))');
      }
      if (raw is! String) throw StateError('Sayfa yanıt vermedi');
      final result = jsonDecode(raw) as Map<String, dynamic>;
      if (result['error'] != null) failures.add('${result['error']}');
      for (final v in ((result['videos'] as List?) ?? const []).cast<Map<String, dynamic>>()) {
        final file = v['file'] as String?, name = '${v['size']}'.replaceAll('×', 'x');
        if (file != null) File('${out.path}/$name.mp4').writeAsBytesSync(base64Decode(file));
        stdout.writeln(
          '${v['size']}: ${(v['seconds'] as num).toStringAsFixed(2)} sn, ${(v['bytes'] as num) ~/ 1024} KB, profil ${v['profile']}'
          '${v['ms'] == null ? '' : ', kodlama ${v['ms']} ms'}',
        );
        if (v['seen'] != v['size']) failures.add('$name: oynatıcı ${v['seen']} görüyor');
        if (((v['seconds'] as num) - ProgressFilm.sampleSeconds).abs() > 0.05) failures.add('$name: süre ${v['seconds']}');
        for (final look in (v['looks'] as List).cast<Map<String, dynamic>>()) {
          final mean = look['mean'] as num, worst = look['worst'] as num;
          File('${out.path}/$name-${look['frame']}.png').writeAsBytesSync(base64Decode(look['png'] as String));
          stdout.writeln('  kare ${look['frame']}: ortalama fark ${mean.toStringAsFixed(2)}, en büyük kayma ${worst.toStringAsFixed(1)}');
          if (mean > 6 || worst > 20) failures.add('$name kare ${look['frame']}: görüntü beklenenden farklı');
        }
      }
    } finally {
      await chrome.close();
      await server.close(force: true);
    }
  } finally {
    site.deleteSync(recursive: true);
  }
  stdout.writeln('Videolar: ${out.path}');
  report(failures);
}

/// Cihazdan gelen videoları ve karelerini sayfanın yanına koyar; sayfaya hangileri olduğunu söyleyen sorguyu döner.
String _copyFilms(Directory from, Directory to) {
  to.createSync();
  final frames = <String, List<String>>{};
  for (final f in from.listSync().whereType<File>()) {
    final name = f.uri.pathSegments.last, parts = name.split('.').first.split('-');
    f.copySync('${to.path}/$name');
    final list = frames.putIfAbsent(parts.first, () => []);
    if (parts.length == 2) list.add(parts.last);
  }
  if (frames.isEmpty) throw StateError('Video yok: ${from.path}');
  return '?${[for (final e in frames.entries) '${e.key}:${e.value.join(',')}'].join(';')}';
}
