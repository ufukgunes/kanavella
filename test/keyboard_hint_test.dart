import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanavella/presentation/widgets/common.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<bool> hintFor(WidgetTester tester, TargetPlatform p, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    debugDefaultTargetPlatformOverride = p;
    late bool shown;
    await tester.pumpWidget(
      Builder(
        builder: (context) {
          shown = showKeyboardHint(context);
          return const SizedBox();
        },
      ),
    );
    debugDefaultTargetPlatformOverride = null;
    tester.view.reset();
    return shown;
  }

  testWidgets('Klavye ipucu telefonda gizli; tablet, masaüstü ve web benzeri ortamda görünür', (tester) async {
    expect(await hintFor(tester, TargetPlatform.android, const Size(412, 915)), isFalse);
    expect(await hintFor(tester, TargetPlatform.iOS, const Size(390, 844)), isFalse);
    expect(await hintFor(tester, TargetPlatform.android, const Size(1280, 800)), isTrue);
    expect(await hintFor(tester, TargetPlatform.windows, const Size(412, 915)), isTrue);
    expect(await hintFor(tester, TargetPlatform.macOS, const Size(1440, 900)), isTrue);
  });
}
