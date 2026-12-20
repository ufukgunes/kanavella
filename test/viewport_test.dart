import 'package:flutter_test/flutter_test.dart';
import 'package:kanavella/domain/math_util.dart';
import 'package:kanavella/renderer/pattern_view.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('Sığdırma Android kenar hareketi payının dışında kalır', () {
    final vp = PatternViewport();
    // 412 dp genişlik, 60×40 desen, her iki kenarda 30 dp geri hareketi payı.
    vp.attach(const Size(412, 400), 60, 40, insets: const EdgeInsets.symmetric(horizontal: 30));
    expect(vp.offset.dx, greaterThanOrEqualTo(30));
    expect(vp.offset.dx + 60 * vp.scale, lessThanOrEqualTo(412 - 30));
    // Yatayda ortalı.
    expect(vp.offset.dx - 30, closeTo(412 - 30 - (vp.offset.dx + 60 * vp.scale), 0.001));

    // Pay yoksa eski davranış: alanın %94'ü.
    final plain = PatternViewport()..attach(const Size(412, 400), 60, 40);
    expect(plain.scale, closeTo(412 / 60 * 0.94, 0.001));
    expect(vp.scale, lessThan(plain.scale));

    // Aşırı pay dar ekranda deseni yok etmez.
    final narrow = PatternViewport()..attach(const Size(100, 400), 60, 40, insets: const EdgeInsets.symmetric(horizontal: 80));
    expect(narrow.scale, greaterThan(0.5));
  });

  test('clampSpan sınırlar yer değiştirse de hata vermez', () {
    expect(clampSpan(5, 0, 10), 5);
    expect(clampSpan(-1, 0, 10), 0);
    expect(clampSpan(11, 0, 10), 10);
    // Yuvarlama: alt sınır üst sınırdan birkaç ulp büyük.
    const a = 112.95238095238096, b = 112.95238095238095;
    expect(() => 3.0.clamp(a, b), throwsArgumentError);
    expect(clampSpan(3, a, b), closeTo(112.952, 0.001));
  });

  test('Çok küçük desen büyük ekranda yakınlaştırılabilir', () {
    final vp = PatternViewport()..attach(const Size(2560, 1600), 10, 10);
    vp.zoomAt(const Offset(100, 100), 1.25);
    expect(vp.scale, lessThanOrEqualTo(PatternViewport.maxScale));
  });
}
