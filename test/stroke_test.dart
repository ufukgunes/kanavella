import 'package:flutter_test/flutter_test.dart';
import 'package:kanavella/domain/grid.dart';
import 'package:kanavella/renderer/pattern_view.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Sürükleme parmağın ilk değdiği hücreden başlar', (tester) async {
    tester.view.physicalSize = const Size(1080, 1000);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    final grid = PatternGrid(60, 40)..cells.fillRange(0, 2400, 0);
    final vp = PatternViewport();
    final cells = <int>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PatternView(
            data: PatternPaintData(grid: grid, colors: const [0xFF8899CC], symbols: const ['A'], gridVersion: 1),
            viewport: vp,
            pointerMode: PointerMode.edit,
            onStrokeCell: cells.add,
          ),
        ),
      ),
    );
    await tester.pump();
    // 5. satır, 5. sütunun ortası.
    final start = vp.offset + Offset(5.5 * vp.scale, 5.5 * vp.scale);
    final g = await tester.startGesture(start);
    for (var i = 1; i <= 20; i++) {
      await g.moveBy(const Offset(10 / 2.625, 0));
      await tester.pump();
    }
    await g.up();
    await tester.pump();
    expect(cells, isNotEmpty);
    expect(cells.first, 5 * 60 + 5, reason: 'ilk hücre ${cells.first % 60}. sütun');
    // Boşluksuz ardışık sütunlar.
    final cols = cells.map((c) => c % 60).toList();
    for (var i = 1; i < cols.length; i++) {
      expect(cols[i] - cols[i - 1], 1);
    }
  });

  testWidgets('İki parmakla yakınlaştırmadan sonra kalan parmak çizim başlatmaz', (tester) async {
    tester.view.physicalSize = const Size(1080, 1000);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    final grid = PatternGrid(60, 40)..cells.fillRange(0, 2400, 0);
    final vp = PatternViewport();
    final cells = <int>[];
    var strokes = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PatternView(
            data: PatternPaintData(grid: grid, colors: const [0xFF8899CC], symbols: const ['A'], gridVersion: 1),
            viewport: vp,
            pointerMode: PointerMode.mark,
            onStrokeStart: () => strokes++,
            onStrokeCell: cells.add,
          ),
        ),
      ),
    );
    await tester.pump();
    final a = await tester.startGesture(const Offset(100, 120), pointer: 1);
    final b = await tester.startGesture(const Offset(260, 240), pointer: 2);
    await tester.pump();
    for (var i = 0; i < 6; i++) {
      await a.moveBy(const Offset(-6, -4));
      await b.moveBy(const Offset(6, 4));
      await tester.pump();
    }
    final zoomed = vp.scale;
    cells.clear();
    strokes = 0;
    // Bir parmak önce kalkar, kalan parmak hareket etmeyi sürdürür.
    await a.up();
    await tester.pump();
    for (var i = 0; i < 12; i++) {
      await b.moveBy(const Offset(8, 3));
      await tester.pump();
    }
    await b.up();
    await tester.pump();
    expect(strokes, 0, reason: 'yakınlaştırmanın kuyruğu işaretleme başlatmamalı');
    expect(cells, isEmpty);
    expect(vp.scale, zoomed);
    // Yeni tek parmak dokunuşu yine çizer.
    final g = await tester.startGesture(const Offset(150, 200), pointer: 3);
    for (var i = 0; i < 10; i++) {
      await g.moveBy(const Offset(6, 0));
      await tester.pump();
    }
    await g.up();
    await tester.pump();
    expect(strokes, 1);
    expect(cells, isNotEmpty);
  });
}
