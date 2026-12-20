// Gizlilik politikasının web sayfasını (web/privacy.html) uygulamadaki metinlerden üretir.
//
//   dart run tool/make_privacy.dart
//
// Play Console ve App Store Connect bir gizlilik politikası adresi ister; web sürümüyle birlikte
// yayınlanan bu sayfanın adresi kullanılabilir.
import 'dart:io';

import 'package:kanavella/app/app_info.dart';
import 'package:kanavella/app/privacy_html.dart';

void main() {
  final f = File('web/privacy.html')..writeAsStringSync(buildPrivacyHtml((p) => File(p).readAsStringSync()));
  stdout.writeln('${f.path}: ${f.lengthSync()} bayt');
  if (kSupportContact.isEmpty) stdout.writeln('Not: kSupportContact boş; metin mağaza sayfasındaki iletişim bilgisine yönlendiriyor.');
}
