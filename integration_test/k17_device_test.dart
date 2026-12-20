// K17 cihaz ölçümü: 500 × 500 / 120 renk, uygulamadaki gibi ayrı Isolate'te üretim,
// iptal + yeniden üretme, 500 × 500 desende yakınlaştırma/kaydırma kare süreleri ve süreç belleği.
//
// Çalıştırma (bağlı cihaz veya öykünücü, profil modu):
//   flutter drive --profile --driver=test_driver/integration_test.dart \
//     --target=integration_test/k17_device_test.dart -d <cihaz>
// Sonuçlar konsola "K17DEVICE" satırları olarak ve build/integration_response_data.json dosyasına yazılır.
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:kanavella/adapters/engine/engine_runner.dart';
import 'package:kanavella/catalog/demo_catalog.dart';
import 'package:kanavella/domain/symbols.dart';
import 'package:kanavella/pattern_engine/demo_images.dart';
import 'package:kanavella/pattern_engine/engine.dart';
import 'package:kanavella/renderer/pattern_view.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final report = <String, Object?>{};

  void log(String key, Object? value) {
    report[key] = value;
    // ignore: avoid_print
    print('K17DEVICE $key=$value');
  }

  int mb(int bytes) => (bytes / (1024 * 1024)).round();

  testWidgets('K17 cihaz: üretim, iptal, çizim ve bellek', (tester) async {
    log('platform', '${Platform.operatingSystem} ${Platform.operatingSystemVersion}');
    log('cpus', Platform.numberOfProcessors);
    log('rssStartMB', mb(ProcessInfo.currentRss));

    final runner = EngineRunner();
    final image = buildDemoParrot(width: 1200, height: 1200);
    PatternRequest req(int cols, int colors) => PatternRequest(
      image: image,
      cols: cols,
      rows: cols,
      maxColors: colors,
      catalog: demoCatalog.threads,
      modes: PaletteMode.values,
      ownedKeys: {for (final t in demoCatalog.threads.take(40)) t.key},
      cleanup: CleanupLevel.balanced,
      transparentMode: TransparentMode.empty,
    );

    // 1) Üretim: üç palet modu, ayrı Isolate. Bellek 50 ms'de bir örneklenir.
    var peak = ProcessInfo.currentRss;
    final sampler = Timer.periodic(const Duration(milliseconds: 50), (_) {
      final r = ProcessInfo.currentRss;
      if (r > peak) peak = r;
    });
    final sw = Stopwatch()..start();
    late OptionsResult res;
    await tester.runAsync(() async {
      res = await runner.generate(req(500, 120)).result;
    });
    final genMs = sw.elapsedMilliseconds;
    sampler.cancel();
    final d = res[PaletteMode.detailed]!;
    expect(d.grid.width, 500);
    expect(d.palette.length, lessThanOrEqualTo(120));
    log('generate500Ms', genMs);
    log('colors', d.palette.length);
    log('rssPeakDuringGenerateMB', mb(peak));

    // 2) Karşılaştırma: 200 × 200 / 60 renk tek başına.
    final sw2 = Stopwatch()..start();
    await tester.runAsync(() => runner.generate(req(200, 60)).result);
    log('generate200Ms', sw2.elapsedMilliseconds);

    // 3) İptal ve yeniden üretme: 500'lük iş başlar, 300 ms sonra 200'lük iş gelir ve ilki iptal edilir.
    // Yalnız son neslin sonucu kabul edilir; iptal edilen iş CPU tutmaya devam etmemeli.
    late int regenMs;
    await tester.runAsync(() async {
      final a = runner.generate(req(500, 120));
      await Future<void>.delayed(const Duration(milliseconds: 300));
      final t = Stopwatch()..start();
      final b = runner.generate(req(200, 60));
      a.cancel();
      Object? aErr;
      try {
        await a.result;
      } catch (e) {
        aErr = e;
      }
      final rb = await b.result;
      regenMs = t.elapsedMilliseconds;
      expect(aErr, isNotNull, reason: 'iptal edilen iş sonuç vermemeli');
      expect(runner.latestGeneration, b.generation);
      expect(rb[PaletteMode.detailed]!.grid.width, 200);
    });
    log('regenerate200AfterCancelMs', regenMs);

    // 3) Çizim: 500 × 500 desen, sığdır → yakınlaştır → kaydır.
    final vp = PatternViewport();
    final data = PatternPaintData(grid: d.grid, colors: [for (final t in d.palette) t.rgb], symbols: assignSymbols(d.palette.length), gridVersion: 1);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PatternView(data: data, viewport: vp),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final timings = <FrameTiming>[];
    void collect(List<FrameTiming> t) => timings.addAll(t);
    SchedulerBinding.instance.addTimingsCallback(collect);
    await (() async {
      final center = vp.size.center(Offset.zero);
      for (var i = 0; i < 30; i++) {
        vp.zoomAt(center, 1.15);
        await tester.pump(const Duration(milliseconds: 16));
      }
      for (var i = 0; i < 60; i++) {
        vp.panBy(const Offset(-12, -8));
        await tester.pump(const Duration(milliseconds: 16));
      }
      for (var i = 0; i < 30; i++) {
        vp.zoomAt(center, 1 / 1.15);
        await tester.pump(const Duration(milliseconds: 16));
      }
    })();
    // Kare süreleri motor tarafından toplu bildirilir; bildirimi bekle.
    await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 2)));
    await tester.pump();
    SchedulerBinding.instance.removeTimingsCallback(collect);
    List<int> ms(int Function(FrameTiming) f) => [for (final t in timings) f(t)]..sort();
    int pct(List<int> v, double p) => v.isEmpty ? -1 : v[((v.length - 1) * p).round()];
    final build = ms((t) => t.buildDuration.inMicroseconds);
    final raster = ms((t) => t.rasterDuration.inMicroseconds);
    log('zoomPanFrames', timings.length);
    log('buildUsP50P90Max', '${pct(build, .5)}/${pct(build, .9)}/${pct(build, 1)}');
    log('rasterUsP50P90Max', '${pct(raster, .5)}/${pct(raster, .9)}/${pct(raster, 1)}');
    log('rssEndMB', mb(ProcessInfo.currentRss));
    log('rssMaxMB', mb(ProcessInfo.maxRss));

    binding.reportData = {...?binding.reportData, 'k17': report};
  });
}
