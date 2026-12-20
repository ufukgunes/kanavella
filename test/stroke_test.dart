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
}
