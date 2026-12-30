import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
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

    /// Görseller gerçek zamanda hazırlanır; yoğun makinede sabit bir süre yetmeyebilir. Yeni veri verilmeden
    /// beklenir, bu yüzden kaybolan son değişiklik burada yine görünmez kalır ve test başarısız olur.
    Future<void> expectMarked(bool value, {String? reason}) async {
      final want = List.filled(8, value);
      for (var i = 0; i < 100; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
        await tester.pump();
        if (listEquals(await marked(), want)) return;
      }
      expect(await marked(), want, reason: reason);
    }

    await frame(0);
    await expectMarked(false);
    // Her karede yeni dokunuş; görsel bir sonraki kareden sonra hazır olur.
    for (var i = 0; i < 8; i++) {
      marks[i] = true;
      await frame(i + 1);
    }
    await expectMarked(true, reason: 'son dokunuş da görünmeli');
  });
}
