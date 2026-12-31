// Gerçek uygulama açılışıyla uçtan uca duman testi: ana ekran, örnek proje, çerçeve görünümü, sekmeler,
// PDF önizleme, toplu iplik girişi, portre şablonu, gizlilik ekranı, isim/tarih deseni. Her adımda ekran görüntüsü alınır.
// Fotoğraf seçici ve mağaza ödemesi sistem arayüzü olduğu için burada denenmez.
//
// Çalıştırma (iOS simülatörü, Android öykünücüsü veya cihaz; cihaz dili İngilizce):
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/app_smoke_test.dart -d <cihaz>
// Görüntüler build/screenshots/ altına yazılır.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:kanavella/main.dart' as app;
import 'package:kanavella/pattern_engine/demo_images.dart';
import 'package:kanavella/pattern_engine/image_input.dart';
import 'package:kanavella/presentation/screens/crop_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('duman: ana akış gerçek eklentilerle çalışır', (tester) async {
    // Görüntüler base64 metin olarak yollanır. Hazır yol her baytı ayrı sayı yazar; on görüntü o kadar büyür ki
    // Android öykünücüsünün adb bağlantısı aktarırken kopar.
    Future<void> shoot(String name) async {
      final bytes = await binding.takeScreenshot(name);
      final data = binding.reportData!..remove('screenshots');
      (data['files'] ??= <String, String>{})['screenshots/$name.png'] = base64Encode(bytes);
    }

    Future<void> waitFor(Finder f, {int seconds = 40}) async {
      final end = DateTime.now().add(Duration(seconds: seconds));
      while (f.evaluate().isEmpty) {
        if (DateTime.now().isAfter(end)) {
          // Görüntü uygulama hâlâ açıkken alınır; test bittikten sonra ekranda yalnız sistem kalır.
          await shoot('zz-timeout');
          fail('Görünmedi: $f');
        }
        await tester.pump(const Duration(milliseconds: 200));
      }
      await tester.pump(const Duration(milliseconds: 600));
    }

    var shot = 0;
    Future<void> screenshot(String name) async {
      // Tek kare yetmez: önizleme resmi ve geçişler bir sonraki karede yerine oturur.
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 250));
      }
      await shoot('${(++shot).toString().padLeft(2, '0')}-$name');
    }

    Future<void> tap(Finder f) async {
      await waitFor(f);
      await tester.tap(f.first);
      await tester.pump(const Duration(milliseconds: 300));
    }

    // Telefonda alt çubuk, geniş ekranda yan ray; bulucu her denemede yeniden değerlendirilir.
    Finder nav(String label) => find.descendant(of: find.byWidgetPredicate((w) => w is NavigationBar || w is NavigationRail), matching: find.text(label));

    Future<void> back() async {
      // Yavaş simülatörde önceki geçiş sürerken iki ekranın "geri" düğmesi birden bulunur; bitmesi beklenir.
      final button = find.byTooltip('Back');
      final end = DateTime.now().add(const Duration(seconds: 20));
      while (button.evaluate().length != 1 && DateTime.now().isBefore(end)) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      await tester.pageBack();
      await tester.pump(const Duration(milliseconds: 600));
    }

    app.main();
    if (Platform.isAndroid) await binding.convertFlutterSurfaceToImage();
    await waitFor(find.text('Choose a photo'));
    await screenshot('home');

    // Örnek proje motorla, ayrı Isolate'te üretilir ve veritabanına yazılır.
    await tap(find.text('Parrot · 60 × 40 · free'));
    await waitFor(nav('Stitch'));
    await screenshot('project');
    await tap(find.text('See it framed'));
    await waitFor(find.byType(RawImage));
    await tap(find.text('In a room'));
    await waitFor(find.textContaining('The mug beside it'));
    await screenshot('framed');
    await back();
    await waitFor(nav('Stitch'));
    await tap(nav('Stitch'));
    await screenshot('stitch');
    await tap(nav('Materials'));
    await screenshot('materials');
    await tap(nav('Share'));
    await screenshot('share');

    // PDF üretilir ve yerel eklentiyle (Printing.raster) sayfa görüntüsüne çevrilir.
    await tap(find.text('Preview and share'));
    await waitFor(find.byType(RawImage), seconds: 60);
    await screenshot('pdf-preview');
    await back();
    await back();
    await waitFor(find.text('Choose a photo'));

    // Kod listesi cihazın veritabanına yazılır.
    await tap(find.byTooltip('My threads'));
    await tap(find.text('Add several'));
    await waitFor(find.textContaining('Owned: 0 of'));
    await tester.enterText(find.byType(TextField), 'k1, K003-K005');
    await tester.pump(const Duration(milliseconds: 300));
    await tap(find.text('Mark codes'));
    await waitFor(find.textContaining('Owned: 4 of'));
    await screenshot('threads');
    await back();
    await back();
    await waitFor(find.text('Choose a photo'));

    // Fotoğraf seçici atlanır: kırpma ekranı örnek resimle açılır, gerisi kullanıcının yoludur.
    final photo = encodePngRgba(buildDemoParrot(width: 900, height: 600));
    unawaited(
      Navigator.of(tester.element(find.text('Choose a photo').first)).push(
        MaterialPageRoute<void>(
          builder: (_) => CropScreen(bytes: photo, fileName: 'photo.png'),
        ),
      ),
    );
    await waitFor(find.text('Portrait template'));
    await tester.ensureVisible(find.text('Portrait template'));
    await tap(find.text('Portrait template'));
    await tap(find.widgetWithText(ChoiceChip, 'Heart'));
    await tester.enterText(find.byType(TextField).first, 'Emma');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump(const Duration(milliseconds: 800));
    await tap(find.text('Apply'));
    await waitFor(find.text('Template: Heart'));
    await screenshot('portrait');
    await tap(find.text('Next'));
    await waitFor(find.text('Template: Heart · Emma'));
    await waitFor(find.textContaining('Colors: '));
    await screenshot('portrait-options');
    await back();
    await back();
    await waitFor(find.text('Choose a photo'));

    // Hazır desen: paket listesi, ücretsiz örnek, isim ekleme. Test yetkisiyle satın alma burada denenmez.
    await tester.ensureVisible(find.text('Ready-made designs'));
    await tap(find.text('Ready-made designs'));
    await waitFor(find.text('Pets'));
    await screenshot('designs');
    await tap(find.bySemanticsLabel('Cat, Free'));
    await waitFor(find.text('Create pattern'));
    await tester.enterText(find.byType(TextField).first, 'Luna');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump(const Duration(milliseconds: 800));
    await screenshot('design');
    await back();
    await back();
    await waitFor(find.text('Choose a photo'));

    await tap(find.byTooltip('Settings'));
    await tester.scrollUntilVisible(find.text('Privacy policy'), 300, scrollable: find.byType(Scrollable).first);
    await tap(find.text('Privacy policy'));
    await waitFor(find.textContaining('Kanavella works on your device'));
    await screenshot('privacy');
    await back();
    await back();

    await tap(find.text('Name or date'));
    await waitFor(find.byType(TextField));
    await tester.enterText(find.byType(TextField).first, 'Emma');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump(const Duration(milliseconds: 800));
    await screenshot('text');
    await tap(find.text('Create pattern'));
    await waitFor(nav('Stitch'));
    await screenshot('text-project');
    await back();
    await waitFor(find.text('Choose a photo'));
    await screenshot('home-after');
    expect(find.text('Name or date'), findsWidgets);
  });
}
