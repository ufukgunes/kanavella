import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:kanavella/catalog/demo_catalog.dart';
import 'package:kanavella/domain/fabric.dart';
import 'package:kanavella/domain/focus_region.dart';
import 'package:kanavella/domain/grid.dart';
import 'package:kanavella/domain/inventory.dart';
import 'package:kanavella/domain/progress.dart';
import 'package:kanavella/domain/project.dart';
import 'package:kanavella/domain/thread_estimate.dart';
import 'package:kanavella/pattern_engine/cleanup.dart';
import 'package:kanavella/pattern_engine/color_science.dart';
import 'package:kanavella/pattern_engine/demo_images.dart';
import 'package:kanavella/pattern_engine/engine.dart';
import 'package:kanavella/pattern_engine/image_input.dart';
import 'package:kanavella/pattern_engine/pixel_font.dart';
import 'package:kanavella/pattern_engine/text_pattern.dart';

void main() {
  group('K01 kumaş hesabı', () {
    test('84 × 56, 14 count, 5 cm pay', () {
      const f = FabricCalc(columns: 84, rows: 56, count: 14, marginCm: 5);
      expect(f.patternWidthCm, closeTo(15.24, 1e-9));
      expect(f.patternHeightCm, closeTo(10.16, 1e-9));
      expect(f.fabricWidthCm, closeTo(25.24, 1e-9));
      expect(f.fabricHeightCm, closeTo(20.16, 1e-9));
      expect(f.shoppingWidthCm, 26);
      expect(f.shoppingHeightCm, 21);
    });

    test('fiziksel ölçüden ilmek: en yakın / aşma', () {
      expect(FabricCalc.stitchesForLength(15.24, LengthUnit.cm, 14), 84);
      expect(FabricCalc.stitchesForLength(15.5, LengthUnit.cm, 14), 85); // 85.43 → 85
      expect(FabricCalc.stitchesForLength(15.5, LengthUnit.cm, 14, noExceed: true), 85);
      expect(FabricCalc.stitchesForLength(15.7, LengthUnit.cm, 14), 87); // 86.54 → 87
      expect(FabricCalc.stitchesForLength(15.7, LengthUnit.cm, 14, noExceed: true), 86);
      expect(FabricCalc.stitchesForLength(6, LengthUnit.inch, 14), 84);
    });
  });

  group('K04 CIEDE2000', () {
    test('referans çift', () {
      final d = deltaE00(50, 2.6772, -79.7751, 50, 0, -82.7485);
      expect(d, closeTo(2.0425, 0.0001));
    });
    test('eşit renkte sıfır ve simetri', () {
      expect(deltaE00(50, 10, -10, 50, 10, -10), 0);
      final a = deltaE00(60, 20, 30, 40, -10, 5);
      final b = deltaE00(40, -10, 5, 60, 20, 30);
      expect(a, closeTo(b, 1e-12));
    });
    test('Sharma tablosundan ek çiftler', () {
      expect(deltaE00(50, 2.5, 0, 50, 0, -2.5), closeTo(4.3065, 0.0001));
      expect(deltaE00(50, 2.5, 0, 73, 25, -18), closeTo(27.1492, 0.0001));
      expect(deltaE00(60.2574, -34.0099, 36.2677, 60.4626, -34.1751, 39.4387), closeTo(1.2644, 0.0001));
    });
  });

  group('K03 tekrar üretilebilirlik', () {
    test('sabit görsel ve tohumla üç çalıştırma aynı', () {
      final image = buildDemoParrot(width: 300, height: 200);
      List<(Uint16List, List<String>)> runs = [];
      for (var r = 0; r < 3; r++) {
        final res = generatePatterns(
          PatternRequest(image: image, cols: 60, rows: 40, maxColors: 12, catalog: demoCatalog.threads, seed: 42),
        )[PaletteMode.detailed]!;
        runs.add((res.grid.cells, res.palette.map((t) => t.code).toList()));
      }
      expect(runs[1].$1, equals(runs[0].$1));
      expect(runs[2].$1, equals(runs[0].$1));
      expect(runs[1].$2, equals(runs[0].$2));
      expect(runs[2].$2, equals(runs[0].$2));
    });
  });

  group('K05 girdi', () {
    test('saydam dış alan siyah hale üretmez, boş kalır', () {
      final image = buildTestPattern(cols: 40, rows: 30, border: 3);
      final res = generatePatterns(
        PatternRequest(image: image, cols: 40, rows: 30, maxColors: 8, catalog: demoCatalog.threads, cleanup: CleanupLevel.detailed),
      )[PaletteMode.detailed]!;
      // Kenar hücreleri boş.
      for (var x = 0; x < 40; x++) {
        expect(res.grid.at(x, 0), kEmptyCell);
        expect(res.grid.at(x, 29), kEmptyCell);
      }
      // Kenara komşu ilk dolu hücre kırmızı bloğa yakın; siyah değil.
      final c = res.grid.at(3, 3);
      final t = res.palette[c];
      expect(t.r > 120, isTrue, reason: 'kenarda siyah hale olmamalı: ${t.hex}');
    });

    test('yarı saydam kenar alfa ağırlıklı: siyaha çekilmez', () {
      // 2×1 görüntü: sol piksel kırmızı opak, sağ piksel siyah tamamen saydam → tek hücre.
      final px = Uint8List.fromList([255, 0, 0, 255, 0, 0, 0, 0]);
      final res = generatePatterns(
        PatternRequest(image: RgbaImage(2, 1, px), cols: 1, rows: 1, maxColors: 3, catalog: demoCatalog.threads),
      )[PaletteMode.detailed]!;
      expect(res.grid.at(0, 0), isNot(kEmptyCell)); // kapsama 0.5
      expect(res.sourceRgb8[0], 255);
      expect(res.sourceRgb8[1], 0);
    });

    test('tek renkli kare tek kod üretir, renk uydurmaz', () {
      final px = Uint8List(50 * 50 * 4);
      for (var i = 0; i < 2500; i++) {
        px[i * 4] = 40;
        px[i * 4 + 1] = 120;
        px[i * 4 + 2] = 200;
        px[i * 4 + 3] = 255;
      }
      final res = generatePatterns(
        PatternRequest(image: RgbaImage(50, 50, px), cols: 20, rows: 20, maxColors: 12, catalog: demoCatalog.threads),
      )[PaletteMode.detailed]!;
      expect(res.palette.length, 1);
      expect(res.uniqueSourceColors, 1);
    });

    test('döndürülmüş JPEG (EXIF yön 6) doğru yönde', () {
      // 40×20 görüntü: sol yarı kırmızı, sağ yarı mavi. EXIF 6 = 90° saat yönünde döndür.
      final im = img.Image(width: 40, height: 20);
      for (var y = 0; y < 20; y++) {
        for (var x = 0; x < 40; x++) {
          im.setPixelRgb(x, y, x < 20 ? 255 : 0, 0, x < 20 ? 0 : 255);
        }
      }
      im.exif.imageIfd.orientation = 6;
      final jpg = img.encodeJpg(im, quality: 95);
      final w = decodeWorkingImage(Uint8List.fromList(jpg));
      expect(w.image.width, 20);
      expect(w.image.height, 40);
      // Döndürmeden sonra üst kısım kırmızı, alt kısım mavi olmalı.
      final top = w.image.pixels.sublist(((5 * 20) + 10) * 4, ((5 * 20) + 10) * 4 + 3);
      final bottom = w.image.pixels.sublist(((35 * 20) + 10) * 4, ((35 * 20) + 10) * 4 + 3);
      expect(top[0] > 200 && top[2] < 60, isTrue, reason: 'üst: $top');
      expect(bottom[2] > 200 && bottom[0] < 60, isTrue, reason: 'alt: $bottom');
    });

    test('desteklenmeyen biçim anlaşılır hata verir', () {
      expect(
        () => probeImage(Uint8List.fromList([1, 2, 3, 4, 5, 6, 7, 8, 9, 10])),
        throwsA(isA<ImageInputException>().having((e) => e.error, 'error', ImageInputError.unsupportedFormat)),
      );
    });
  });

  group('K07 dağınık ilmek temizliği', () {
    PatternGrid gridFrom(List<String> rows) {
      final g = PatternGrid(rows[0].length, rows.length);
      for (var y = 0; y < rows.length; y++) {
        for (var x = 0; x < rows[y].length; x++) {
          final ch = rows[y][x];
          g.set(x, y, ch == '.' ? kEmptyCell : int.parse(ch));
        }
      }
      return g;
    }

    final paletteLab = Float64List.fromList([
      ...[50.0, 60.0, 40.0], // 0 kırmızımsı
      ...[50.0, 0.0, -50.0], // 1 mavimsi
      ...[20.0, 0.0, 0.0], // 2 koyu
    ]);

    test('aday nokta temizlenir, korunan ve çapraz çizgi değişmez, boş doldurulmaz', () {
      final g = gridFrom(['0000000000', '0001000000', '0000000200', '0000000020', '0000000002', '0000020000', '00000000..', '0000000.1.']);
      final protect = BitMask(g.length);
      protect[g.index(5, 5)] = true; // "göz"
      // Kaynak örnekleri: hepsi 0 rengine yakın → maliyet ≤ 0.
      final src = Float64List(g.length * 3);
      for (var i = 0; i < g.length; i++) {
        src.setAll(i * 3, [50.0, 60.0, 40.0]);
      }
      final res = cleanupIsolated(grid: g, level: CleanupLevel.balanced, sourceLab: src, paletteLab: paletteLab, protect: protect);
      expect(res.grid.at(3, 1), 0, reason: 'izole nokta temizlenmeli');
      expect(res.grid.at(5, 5), 2, reason: 'korunan göz değişmemeli');
      expect(res.grid.at(7, 2), 2, reason: 'çapraz çizgi korunmalı');
      expect(res.grid.at(8, 3), 2);
      expect(res.grid.at(9, 4), 2);
      expect(res.grid.at(8, 6), kEmptyCell, reason: 'boş alan doldurulmaz');
      expect(res.grid.at(8, 7), 1, reason: 'boş sınırlı nokta değişmez');
      // Geri alma tam eşleşir.
      final undone = res.grid.copy();
      for (var k = 0; k < res.changedIndices.length; k++) {
        undone.cells[res.changedIndices[k]] = res.oldValues[k];
      }
      expect(undone.cells, equals(g.cells));
    });

    test('maliyet eşiği aşılırsa temizlenmez; Detaylı hiç değiştirmez', () {
      final g = gridFrom(['000', '010', '000']);
      final src = Float64List(9 * 3);
      for (var i = 0; i < 9; i++) {
        src.setAll(i * 3, [50.0, 60.0, 40.0]);
      }
      src.setAll(4 * 3, [50.0, 0.0, -50.0]); // merkez gerçekten mavi
      final res = cleanupIsolated(grid: g, level: CleanupLevel.easy, sourceLab: src, paletteLab: paletteLab);
      expect(res.grid.at(1, 1), 1);
      final d = cleanupIsolated(grid: gridFrom(['000', '010', '000']), level: CleanupLevel.detailed, sourceLab: null, paletteLab: paletteLab);
      expect(d.changedCount, 0);
    });
  });

  group('Odak bölgesi (kırpmada "odak bölgesini koru")', () {
    test('bölgedeki ilmekleri temizleme değiştirmez; maske sonuca taşınır', () {
      final image = buildDemoParrot(width: 300, height: 200);
      PatternResult run(CleanupLevel level, FocusRegion? focus) => generatePatterns(
        PatternRequest(image: image, cols: 60, rows: 40, maxColors: 20, catalog: demoCatalog.threads, cleanup: level, focus: focus),
      )[PaletteMode.detailed]!;
      String key(PatternResult r, int i) {
        final c = r.grid.cells[i];
        return c == kEmptyCell ? '-' : r.palette[c].key;
      }

      final raw = run(CleanupLevel.detailed, null);
      final cleaned = run(CleanupLevel.easy, null);
      expect(cleaned.cleanupChanged, isNotEmpty, reason: 'görselde temizlenecek nokta olmalı');
      expect(cleaned.protect, isNull);

      // Tüm kadraj korunursa hiçbir ilmek değişmez.
      final all = run(CleanupLevel.easy, const FocusRegion(0, 0, 1, 1));
      expect(all.cleanupChanged, isEmpty);
      for (var i = 0; i < raw.grid.length; i++) {
        expect(key(all, i), key(raw, i));
      }

      // Kısmi bölge: içi ham atamayla aynı; dışı temizlenebilir.
      const focus = FocusRegion(0.25, 0.2, 0.5, 0.5);
      final part = run(CleanupLevel.easy, focus);
      final mask = focus.toMask(60, 40);
      expect(part.protect!.bytes, equals(mask.bytes));
      expect(part.cleanupChanged.where((i) => mask[i]), isEmpty);
      for (var i = 0; i < raw.grid.length; i++) {
        if (mask[i]) expect(key(part, i), key(raw, i), reason: 'hücre $i');
      }
    });

    test('maske, sınırlar ve ayar kaydı', () {
      const f = FocusRegion(0.5, 0.5, 0.5, 0.5);
      final m = f.toMask(4, 4);
      expect(
        [
          for (var i = 0; i < 16; i++)
            if (m[i]) i,
        ],
        [10, 11, 14, 15],
      );
      // Tek hücreden küçük bölge kaybolmaz: merkezindeki hücre korunur.
      final tiny = const FocusRegion(0.1, 0.1, 0.01, 0.01).toMask(4, 4);
      expect(
        [
          for (var i = 0; i < 16; i++)
            if (tiny[i]) i,
        ],
        [0],
      );
      expect(FocusRegion.fromJson(f.toJson()), f);
      expect(FocusRegion.fromJson({'l': 0.8, 't': 0, 'w': 0.5, 'h': 0.5}), isNull, reason: 'kadraj dışına taşan değer');
      expect(FocusRegion.fromJson('bozuk'), isNull);
      final s = GenerationSettings(cols: 10, rows: 8, focus: f);
      expect(GenerationSettings.fromJson(s.toJson()).focus, f);
      expect(GenerationSettings.fromJson(const GenerationSettings(cols: 1, rows: 1).toJson()).focus, isNull);
      final moved = f.moved(0.9, 0.9);
      expect(moved.right <= 1 && moved.bottom <= 1, isTrue);
      expect(f.scaled(10), const FocusRegion(0, 0, 1, 1));
      expect(f.scaled(0.001).width, FocusRegion.minSide);
    });
  });

  group('K08 ilerleme', () {
    test('4.704 kare, 504 boş, 1.050 tamamlanmış → %25', () {
      final g = PatternGrid(84, 56);
      for (var i = 0; i < g.length; i++) {
        g.cells[i] = i < 504 ? kEmptyCell : 0;
      }
      final m = BitMask(g.length);
      // Boş hücreleri işaretlemeye çalış (sayılmamalı).
      for (var i = 0; i < 504; i++) {
        m[i] = true;
      }
      for (var i = 504; i < 504 + 1050; i++) {
        m[i] = true;
      }
      final s = summarizeProgress(g, m);
      expect(s.total, 4200);
      expect(s.done, 1050);
      expect(s.fraction, closeTo(0.25, 1e-12));
    });

    test('sürüklemede aynı kare iki kez tersine dönmez', () {
      final g = PatternGrid(10, 1)..cells.fillRange(0, 10, 0);
      final m = BitMask(10);
      final stroke = MarkStroke(grid: g, marks: m);
      for (final i in [0, 1, 2, 1, 0, 1, 2, 3]) {
        stroke.touch(i);
      }
      expect(summarizeProgress(g, m).done, 4);
      expect(stroke.changed.length, 4);
    });

    test('renk odağı diğer renkleri işaretlemez; boş grid için iş yok', () {
      final g = PatternGrid(4, 1, Uint16List.fromList([0, 1, 0, kEmptyCell]));
      final m = BitMask(4);
      final stroke = MarkStroke(grid: g, marks: m, focusColor: 0);
      for (var i = 0; i < 4; i++) {
        stroke.touch(i);
      }
      expect(m[0], isTrue);
      expect(m[1], isFalse);
      expect(m[3], isFalse);
      expect(summarizeProgress(PatternGrid(3, 3), BitMask(9)).fraction, isNull);
    });

    test('iki parmak başladığında bekleyen işaretleme iptal edilir', () {
      final g = PatternGrid(5, 1)..cells.fillRange(0, 5, 0);
      final m = BitMask(5);
      final s = MarkStroke(grid: g, marks: m)
        ..touch(0)
        ..touch(1);
      s.cancel();
      expect(m.countSet, 0);
    });
  });

  group('K12 iplik tahmini', () {
    test('kalibre örnek: 9,9 m, 5,9 m açık, 1 çile', () {
      const cal = UsageCalibration(metersPer100Stitches: 1.5, strandsUsed: 2, wastePct: 10);
      final need = estimateNeed(stitches: 300, count: 14, cal: cal);
      expect(need.singleStrandMeters, closeTo(9.9, 1e-9));
      const inv = InventoryEntry(brand: 'X', code: '1', stockMeters: 4, skeinLengthM: 8, skeinStrands: 6);
      expect(inv.skeinCapacityM, 48);
      final line = shoppingFor(need, inv);
      expect(line.shortfallMeters, closeTo(5.9, 1e-9));
      expect(line.skeinsToBuy, 1);
      expect(line.state, StockState.short);
    });

    test('ayrılamayan ip kat ile çarpılmaz; bilinmeyen stok sıfır değildir', () {
      const inv = InventoryEntry(brand: 'X', code: '1', stockMeters: 0, skeinLengthM: 8, skeinStrands: 6, separable: false);
      expect(inv.skeinCapacityM, 8);
      final need = estimateNeed(stitches: 300, count: 14, cal: const UsageCalibration(metersPer100Stitches: 1.5));
      expect(shoppingFor(need, inv).skeinsToBuy, 2); // 9,9 / 8
      const unknown = InventoryEntry(brand: 'X', code: '1');
      final l = shoppingFor(need, unknown);
      expect(l.state, StockState.unknownStock);
      expect(l.skeinsToBuy, isNull);
    });

    test('geometrik ön uzunluk', () {
      expect(frontCrossLengthMm(14), closeTo(2 * 1.4142135623730951 * 25.4 / 14, 1e-12));
    });
  });

  group('İsim/tarih', () {
    test('İpek Gümüş · 15.06.2025 desteklenir', () {
      expect(unsupportedChars('İpek Gümüş · 15.06.2025'), isEmpty);
      final r = buildTextPattern(TextPatternSpec(lines: const ['İpek Gümüş', '15.06.2025'], textThread: demoCatalog.threads.first));
      expect(r.ok, isTrue);
      expect(r.grid!.stitchCount, greaterThan(50));
    });
    test('desteklenmeyen harf sessizce düşürülmez', () {
      final r = buildTextPattern(TextPatternSpec(lines: const ['Ab€ç'], textThread: demoCatalog.threads.first));
      expect(r.ok, isFalse);
      expect(r.unsupported, contains('€'));
    });
    test('beş dilin özel harfleri', () {
      expect(unsupportedChars('ÇçĞğİıÖöŞşÜü ÄäßÁáÉéÍíÓóÚúÑñ¿¡ ÂâÃãÀàÊêÔôÕõ'), isEmpty);
    });
  });

  test('demo kataloğu K001 ve K003 içerir, demo işaretli', () {
    final codes = demoCatalog.threads.map((t) => t.code).toSet();
    expect(codes.contains('K001'), isTrue);
    expect(codes.contains('K003'), isTrue);
    expect(demoCatalog.threads.every((t) => t.isDemo), isTrue);
    expect(demoCatalog.info.isDemo, isTrue);
    expect(demoCatalog.threads.length, greaterThanOrEqualTo(120));
  });
}
