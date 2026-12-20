import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanavella/domain/grid.dart';
import 'package:kanavella/renderer/pattern_view.dart';
import 'package:material_ui/material_ui.dart';

/// Katman görselleri eşzamansız üretilir: ara sonuçlar görünmeli, son değişiklik kaybolmamalı.
void main() {
  testWidgets('Art arda işaretlemede katman geride kalmaz, son durum çizilir', (tester) async {
    final grid = PatternGrid(8, 1)..cells.fillRange(0, 8, 0);
    final marks = BitMask(8);
    final vp = PatternViewport();
    final key = GlobalKey();
    Future<void> frame(int version) => tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: RepaintBoundary(
            key: key,
            child: SizedBox(
              width: 240,
              height: 30,
              child: PatternView(
                data: PatternPaintData(
                  grid: grid,
                  colors: const [0xFFFF0000],
                  symbols: const ['A'],
                  gridVersion: 1,
                  marksVersion: version,
                  progress: marks,
                  showProgress: true,
                ),
                viewport: vp,
                mode: PatternViewMode.photo,
              ),
            ),
          ),
        ),
      ),
    );

    /// Hücrenin köşesine yakın noktanın yeşil bileşeni (işaretli hücrede örtü yeşili artırır).
    Future<List<bool>> marked() async => (await tester.runAsync(() async {
      final img = await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
      final px = (await img.toByteData(format: ui.ImageByteFormat.rawRgba))!;
      final out = <bool>[];
      for (var i = 0; i < 8; i++) {
        final x = (vp.offset.dx + (i + 0.15) * vp.scale).round(), y = (vp.offset.dy + 0.5 * vp.scale).round();
        out.add(px.getUint8((y * img.width + x) * 4 + 1) > 60);
      }
      img.dispose();
      return out;
    }))!;
    Future<void> work() => tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));

    await frame(0);
    await work();
    await tester.pump();
    expect(await marked(), List.filled(8, false));
    // Her karede yeni dokunuş; görsel bir sonraki kareden sonra hazır olur.
    for (var i = 0; i < 8; i++) {
      marks[i] = true;
      await frame(i + 1);
    }
    await work();
    await tester.pump();
    await work();
    await tester.pump();
    expect(await marked(), List.filled(8, true), reason: 'son dokunuş da görünmeli');
  });
}
