import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' show Offset, Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:kanavella/adapters/video/mp4_muxer.dart';
import 'package:kanavella/adapters/video/video_adapter.dart';
import 'package:kanavella/adapters/video/video_encoder.dart';
import 'package:kanavella/app/film_export.dart';
import 'package:kanavella/domain/grid.dart';
import 'package:kanavella/domain/progress_film.dart';
import 'package:kanavella/domain/stitch_order.dart';
import 'package:kanavella/renderer/film_canvas.dart';
import 'package:kanavella/renderer/film_renderer.dart';
import 'package:kanavella/renderer/pattern_view.dart';

/// İlerleme videosu (şartname §13 E21: K34).
const _colors = [0xC0392B, 0x2E86C1, 0xF7DC6F, 0x1E8449, 0xFDFEFE];

PatternGrid _grid(int w, int h, {int empty = 7}) {
  final g = PatternGrid(w, h);
  for (var i = 0; i < g.length; i++) {
    g.cells[i] = i % empty == empty - 1 ? kEmptyCell : (i ~/ 3) % _colors.length;
  }
  return g;
}

PatternPaintData _data(PatternGrid g) => PatternPaintData(grid: g, colors: _colors, symbols: const [], gridVersion: 0);

/// [share] oranında rastgele işlenmiş, sırası kayıtlı desen; ilk [unknown] ilmeğin sırası bilinmez.
ProgressFilm _film(PatternGrid g, {double share = 1, int unknown = 0, int seed = 1}) {
  final cells = [
    for (var i = 0; i < g.length; i++)
      if (g.cells[i] != kEmptyCell) i,
  ]..shuffle(Random(seed));
  final done = BitMask(g.length), order = StitchOrder(g.length);
  final n = (cells.length * share).round();
  for (var k = 0; k < n; k++) {
    done[cells[k]] = true;
    if (k >= unknown) order.mark([cells[k]], DateTime(2027, 1, 1 + 3 * (k - unknown) ~/ (n - unknown)));
  }
  return ProgressFilm(grid: g, progress: done, order: order);
}

class _FakeEncoder implements VideoEncoder {
  final List<Uint8List> frames = [];
  bool cancelled = false;
  int? failAt;

  @override
  Future<void> add(Uint8List i420) async {
    if (frames.length == failAt) throw StateError('kodlayıcı durdu');
    frames.add(Uint8List.fromList(i420));
  }

  @override
  Future<Uint8List> finish() async => Uint8List(3);

  @override
  Future<void> cancel() async => cancelled = true;
}

class _FakeVideo extends VideoAdapter {
  const _FakeVideo(this.encoder);
  final _FakeEncoder encoder;

  @override
  Future<VideoEncoder> open({required int width, required int height, required int fps}) async => encoder;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('K34 ilerleme videosu', () {
    test('Akış: sırası bilinmeyenler baştan görünür, kalanlar işlendikleri sırayla ve günüyle gelir', () {
      final g = PatternGrid(4, 3)..cells.fillRange(0, 12, 0);
      g.cells[11] = kEmptyCell;
      final done = BitMask(12), order = StitchOrder(12);
      for (final i in [0, 1, 7, 8, 2, 5]) {
        done[i] = true;
      }
      order
        ..mark([8, 7], DateTime(2027, 1, 5, 23))
        ..mark([5, 3], DateTime(2027, 1, 9, 1)) // 3'ün işareti sonradan kaldırıldı
        ..mark([2], DateTime(2027, 1, 9, 2));
      final f = ProgressFilm(grid: g, progress: done, order: order);
      expect(f.before, [0, 1]);
      expect(f.cells, [8, 7, 5, 2]);
      expect(f.total, 11);
      expect([for (var k = 0; k <= 4; k++) f.percentAt(k)], [18, 27, 36, 45, 54]);
      expect([for (var k = 0; k <= 4; k++) f.dayAt(k)!.day], [5, 5, 5, 9, 9]);

      for (final seconds in [ProgressFilm.sampleSeconds, ...ProgressFilm.fullSeconds]) {
        final n = ProgressFilm.framesFor(seconds);
        final shown = [for (var k = 0; k < n; k++) f.shownAt(k, n)];
        expect(shown.first, 0);
        expect(shown[10], 0, reason: 'başta kısa bir bekleme');
        expect(shown.sublist(n - 45).toSet(), {4}, reason: 'sonda biten iş görülür');
        expect(shown, [...shown]..sort());
      }
      final none = ProgressFilm(grid: g, progress: BitMask(12), order: order);
      expect(none.isEmpty, isTrue);
      expect(none.dayAt(0), isNull);
    });

    test('Yerleşim: hücreler çerçevenin içinde, aralıksız ve örtüşmesiz; yazı desenin hemen altında', () {
      for (final (w, h) in [(1, 1), (10, 6), (60, 40), (40, 60), (187, 113), (500, 500), (500, 3), (3, 500)]) {
        for (final (fw, fh) in [(720, 720), (1080, 1080), (1080, 1920)]) {
          for (final caption in [true, false]) {
            final l = FilmLayout(cols: w, rows: h, width: fw, height: fh, caption: caption);
            final first = l.rectOf(0), last = l.rectOf(w * h - 1), name = '$w×$h $fw×$fh';
            expect(first.left >= 0 && first.top >= 0 && last.right <= fw && last.bottom <= fh, isTrue, reason: name);
            expect((first.left - (fw - last.right)).abs(), lessThanOrEqualTo(1), reason: '$name ortada');
            for (var x = 1; x < w; x++) {
              final a = l.rectOf(x - 1), b = l.rectOf(x);
              expect(b.left, a.right, reason: name);
              expect(b.right, greaterThan(b.left), reason: name);
            }
            for (var y = 1; y < h; y++) {
              expect(l.rectOf(y * w).top, l.rectOf((y - 1) * w).bottom, reason: name);
            }
            expect(l.caption.top, last.bottom);
            expect(l.caption.bottom, lessThanOrEqualTo(fh), reason: name);
            expect(l.caption.bottom > l.caption.top, caption);
          }
        }
      }
    });

    test('Kare, o ana kadar işlenen ilmeklerin yeniden çizimiyle aynıdır; ileri geri sarınca değişmez', () async {
      for (final (g, px) in [(_grid(23, 17), 360), (_grid(150, 90), 300)]) {
        final film = _film(g, share: 0.8, unknown: 30);
        final r = await FilmRenderer.create(_data(g), film, width: px, height: px);
        expect(r.layout.stitches, g.width == 23);
        for (final count in [0, 1, film.cells.length ~/ 3, film.cells.length, 40, 0]) {
          await r.show(count);
          final only = PatternGrid(g.width, g.height);
          for (final i in [...film.before, ...film.cells.take(count)]) {
            only.cells[i] = g.cells[i];
          }
          final direct = (await renderFilmLayers(_data(only), r.layout)).full;
          expect(r.rgba, direct, reason: '${g.width}×${g.height}, $count ilmek');
        }
      }
    });

    test('Yazı şeridi yalnız kendi yerini boyar ve değişince yenilenir', () async {
      final g = _grid(20, 12), film = _film(g);
      final r = await FilmRenderer.create(_data(g), film, width: 360, height: 640, caption: (n) => '5 Oca 2027 · %${film.percentAt(n)}');
      final plain = await FilmRenderer.create(_data(g), film, width: 360, height: 640);
      expect(plain.layout.caption.bottom, plain.layout.caption.top);
      final strips = <PixelRect>[];
      await r.show(3, changed: strips.add);
      expect(strips, hasLength(4), reason: 'üç hücre ve yazı');
      strips.clear();
      await r.show(4, changed: strips.add);
      expect(film.percentAt(3), film.percentAt(4));
      expect(strips, hasLength(1), reason: 'yazı aynı kaldı, yeniden çizilmedi');
      int at(int x, int y) => Uint32List.sublistView(r.rgba)[y * 360 + x];
      final c = r.layout.caption, fabric = at(0, 0);
      var ink = 0;
      for (var y = 0; y < 640; y++) {
        for (var x = 0; x < 360; x++) {
          if (at(x, y) == fabric) continue;
          if (y >= c.top && y < c.bottom) ink++;
          expect(y < c.bottom, isTrue, reason: 'şeridin altı boş kumaş');
        }
      }
      expect(ink, greaterThan(100));
    });

    test('Renk düzlemleri: yalnız değişen yeri hesaplamak bütün kareyi çevirmekle aynıdır, renkler geri gelir', () async {
      final g = _grid(31, 19), film = _film(g, share: 0.9);
      final r = await FilmRenderer.create(_data(g), film, width: 270, height: 480, caption: (n) => '$n');
      const whole = (left: 0, top: 0, right: 270, bottom: 480);
      final step = I420Frame(270, 480)..update(r.rgba, whole);
      for (final n in [5, 60, 200, 100, film.cells.length]) {
        await r.show(n, changed: (rect) => step.update(r.rgba, rect));
        expect(step.bytes, (I420Frame(270, 480)..update(r.rgba, whole)).bytes);
      }
      // Düz renkli alanlar BT.709 formülüyle geri çevrilince en çok 2 birim oynar.
      for (final rgb in [..._colors, 0x000000, 0xFFFFFF, 0xF3EFE6, 0xFF0000, 0x00FF00, 0x0000FF]) {
        final px = Uint8List(4 * 4 * 4);
        for (var i = 0; i < 16; i++) {
          px.setAll(i * 4, [rgb >> 16, (rgb >> 8) & 255, rgb & 255, 255]);
        }
        final b = (I420Frame(4, 4)..update(px, (left: 0, top: 0, right: 4, bottom: 4))).bytes;
        final y = (b[0] - 16) * 255 / 219, u = (b[16] - 128) * 255 / 224, v = (b[20] - 128) * 255 / 224;
        final back = [y + 1.5748 * v, y - 0.1873 * u - 0.4681 * v, y + 1.8556 * u];
        for (var k = 0; k < 3; k++) {
          expect(back[k], closeTo((rgb >> (16 - 8 * k)) & 255, 2), reason: rgb.toRadixString(16));
        }
      }
      expect(() => I420Frame(3, 4), throwsArgumentError);
    });

    test('Dosyaya çevirme: her kare sırayla gider, son kare varılan yerdir; vazgeçince ve hatada kodlayıcı bırakılır', () async {
      final g = _grid(12, 9), film = _film(g, share: 0.7);
      Future<FilmRenderer> renderer() => FilmRenderer.create(_data(g), film, width: 90, height: 90);
      final r = await renderer();
      await r.show(film.cells.length); // önizleme sonda kalmış olsa da dosya baştan başlar
      final ok = _FakeEncoder();
      final progress = <double>[];
      expect(await exportFilm(r, video: _FakeVideo(ok), seconds: 6, onProgress: progress.add, cancelled: () => false), isNotNull);
      expect(ok.frames, hasLength(180));
      expect(ok.cancelled, isFalse);
      expect(progress, [...progress]..sort());
      const whole = (left: 0, top: 0, right: 90, bottom: 90);
      final fresh = await renderer();
      expect(ok.frames.first, (I420Frame(90, 90)..update(fresh.rgba, whole)).bytes);
      await fresh.show(film.cells.length);
      expect(ok.frames.last, (I420Frame(90, 90)..update(fresh.rgba, whole)).bytes);

      final stopped = _FakeEncoder();
      expect(await exportFilm(r, video: _FakeVideo(stopped), seconds: 6, onProgress: (_) {}, cancelled: () => stopped.frames.length == 40), isNull);
      expect(stopped.cancelled, isTrue);

      final broken = _FakeEncoder()..failAt = 25;
      await expectLater(exportFilm(r, video: _FakeVideo(broken), seconds: 6, onProgress: (_) {}, cancelled: () => false), throwsStateError);
      expect(broken.cancelled, isTrue);
    });

    test('MP4 paketi: kutular tutarlıdır, her karenin yeri ve uzunluğu doğrudur, ayar birimleri başlıktadır', () {
      final sps = [0x67, 0x64, 0x00, 0x28, 0xAC, 0x01], pps = [0x68, 0xEE, 0x3C, 0x80];
      final m = Mp4Muxer(width: 1080, height: 1920, fps: 30);
      expect(m.finish, throwsFormatException);
      final units = [
        for (var i = 0; i < 65; i++) [if (i % 60 == 0) 0x65 else 0x41, for (var k = 0; k < 5 + i % 9; k++) 1 + (i * 7 + k) % 200],
      ];
      for (var i = 0; i < units.length; i++) {
        final key = i % 60 == 0;
        m.add(
          Uint8List.fromList([
            0, 0, 0, 1, 0x09, 0xF0, //
            if (key) ...[0, 0, 0, 1, ...sps, 0, 0, 0, 1, ...pps],
            ...[0, 0, if (i.isEven) 0, 1, ...units[i]],
          ]),
          key: key,
        );
      }
      final file = m.finish(), view = ByteData.sublistView(file);
      // Düz kutu listesi: ad → içerik.
      final boxes = <String, Uint8List>{};
      void walk(int from, int to) {
        while (from < to) {
          final n = view.getUint32(from), type = String.fromCharCodes(file, from + 4, from + 8);
          expect(n >= 8 && from + n <= to, isTrue, reason: type);
          boxes[type] = Uint8List.sublistView(file, from + 8, from + n);
          if (const {'moov', 'trak', 'mdia', 'minf', 'stbl', 'dinf'}.contains(type)) walk(from + 8, from + n);
          if (type == 'stsd' || type == 'dref') walk(from + 16, from + n);
          if (type == 'avc1') walk(from + 8 + 78, from + n);
          from += n;
        }
        expect(from, to);
      }

      walk(0, file.length);
      expect(boxes.keys, containsAll(['ftyp', 'mvhd', 'tkhd', 'mdhd', 'hdlr', 'vmhd', 'url ', 'avcC', 'colr', 'stts', 'stss', 'stsc', 'mdat']));
      int u32(String box, int at) => ByteData.sublistView(boxes[box]!).getUint32(at);
      expect(boxes['avcC'], [1, 0x64, 0, 0x28, 0xFF, 0xE1, 0, 6, ...sps, 1, 0, 4, ...pps, 0xFD, 0xF8, 0xF8, 0]);
      expect([u32('tkhd', 76) >> 16, u32('tkhd', 80) >> 16], [1080, 1920]);
      expect(u32('mvhd', 16) / u32('mvhd', 12), closeTo(65 / 30, 1e-9), reason: 'süre');
      expect([u32('stts', 8), u32('stts', 12)], [65, 3000]);
      expect([u32('stss', 4), u32('stss', 8), u32('stss', 12)], [2, 1, 61]);
      expect(u32('stsz', 8), 65);
      var at = u32('stco', 8);
      for (var i = 0; i < 65; i++) {
        final n = u32('stsz', 12 + i * 4);
        expect(n, 4 + units[i].length);
        expect(view.getUint32(at), units[i].length);
        expect(Uint8List.sublistView(file, at + 4, at + n), units[i], reason: 'kare $i');
        at += n;
      }
      expect(at, file.length);
    });
  });

  test('Yerleşim boyutları kodlayıcıya uygundur: çift sayı', () {
    for (final tall in [true, false]) {
      for (final full in [true, false]) {
        final s = ProgressFilm.sizeFor(tall: tall, full: full);
        expect(s.$1.isEven && s.$2.isEven, isTrue);
        expect(Size(s.$1 * 1.0, s.$2 * 1.0).contains(const Offset(719, 719)), isTrue);
      }
    }
  });
}
