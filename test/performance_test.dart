import 'package:flutter_test/flutter_test.dart';
import 'package:kanavella/catalog/demo_catalog.dart';
import 'package:kanavella/domain/grid.dart';
import 'package:kanavella/domain/progress.dart';
import 'package:kanavella/pattern_engine/demo_images.dart';
import 'package:kanavella/pattern_engine/engine.dart';
import 'package:kanavella/pattern_engine/stats.dart';

/// K17: 500 × 500 / 120 renk hedefi. Süreler bu makinede ölçülür ve docs/PERFORMANCE.md'ye işlenir.
void main() {
  test('K17 500×500, 120 renk, üç palet modu', () {
    final img = buildDemoParrot(width: 1200, height: 1200);
    final sw = Stopwatch()..start();
    var lastStage = '';
    final stageTimes = <String, int>{};
    final res = generatePatterns(
      PatternRequest(
        image: img,
        cols: 500,
        rows: 500,
        maxColors: 120,
        catalog: demoCatalog.threads,
        modes: PaletteMode.values,
        ownedKeys: {for (final t in demoCatalog.threads.take(40)) t.key},
        cleanup: CleanupLevel.balanced,
        transparentMode: TransparentMode.empty,
      ),
      onProgress: (s, _) {
        if (s.name != lastStage) {
          stageTimes[s.name] = sw.elapsedMilliseconds;
          lastStage = s.name;
        }
      },
    );
    final total = sw.elapsedMilliseconds;
    final d = res[PaletteMode.detailed]!;
    expect(d.ok, isTrue);
    expect(d.grid.width, 500);
    expect(d.grid.height, 500);
    expect(d.palette.length, lessThanOrEqualTo(120));
    expect(res[PaletteMode.owned]!.palette.length, lessThanOrEqualTo(40));

    // İşaretleme ve istatistik: 250 000 hücrede satır işaretleme ve özet.
    final marks = BitMask(d.grid.length);
    final sw2 = Stopwatch()..start();
    for (var y = 0; y < 500; y++) {
      for (final i in rowIndices(d.grid, y)) {
        marks[i] = true;
      }
    }
    final s = summarizeProgress(d.grid, marks);
    final markMs = sw2.elapsedMilliseconds;
    expect(s.complete, isTrue);
    final sw3 = Stopwatch()..start();
    final st = computeStats(d.grid);
    final statsMs = sw3.elapsedMilliseconds;
    expect(st.stitches, greaterThan(0));
    // ignore: avoid_print
    print(
      'K17 total=${total}ms stages=$stageTimes colors=${d.palette.length} '
      'meanΔE=${d.meanDeltaE.toStringAsFixed(2)} p95=${d.p95DeltaE.toStringAsFixed(2)} '
      'markAll=${markMs}ms stats=${statsMs}ms',
    );
    // Masaüstü test makinesinde üst sınır; mobil ölçüm cihazda ayrıca yapılmalı.
    expect(total, lessThan(60000));
  }, timeout: const Timeout(Duration(minutes: 3)));
}
