// Yayın öncesi denetim: depoda düzeltilebilecek hataları ve kişinin yapması gereken işleri ayrı listeler.
//
//   dart run tool/release_check.dart
//
// Çıkış kodu: depoda hata varsa 1, yoksa 0 (kalan dış engeller kodu etkilemez).
import 'dart:convert';
import 'dart:io';

import 'package:image/image.dart' as img;
import 'package:kanavella/app/app_info.dart';
import 'package:kanavella/app/privacy_html.dart';
import 'package:kanavella/catalog/demo_catalog.dart';
import 'package:kanavella/designs/catalog.dart';

const _appId = 'com.guneslabs.kanavella';
const _langs = ['en', 'tr', 'de', 'es', 'pt'];
const _play = {'title': 30, 'short_description': 80, 'full_description': 4000, 'release_notes': 500};
const _ios = {'name': 30, 'subtitle': 30, 'keywords': 100, 'promotional_text': 170, 'description': 4000, 'release_notes': 4000};
const _shots = {'phone': (1080, 1920), 'iphone': (1320, 2868), 'ipad': (2064, 2752)};

final _errors = <String>[], _todo = <String>[], _ok = <String>[];

String _read(String path) => File(path).readAsStringSync().replaceAll('\r\n', '\n');

void _check(bool ok, String good, String bad) => (ok ? _ok : _errors).add(ok ? good : bad);

void main() {
  // Sürüm ve kimlikler
  final version = RegExp(r'^version: (\S+)\+(\d+)$', multiLine: true).firstMatch(_read('pubspec.yaml'));
  _check(version?[1] == kAppVersion, 'Sürüm $kAppVersion+${version?[2]}', 'Sürüm uyuşmuyor: pubspec ${version?[1]}, uygulama $kAppVersion');
  _check(
    _read('android/app/build.gradle.kts').contains('applicationId = "$_appId"') &&
        _read('ios/Runner.xcodeproj/project.pbxproj').contains('PRODUCT_BUNDLE_IDENTIFIER = $_appId;'),
    'Uygulama kimliği iki platformda aynı ($_appId)',
    'Uygulama kimliği Android ve iOS arasında farklı',
  );
  final guide = _read('docs/RELEASE.md'), review = _read('store/DECLARATIONS.md');
  final missing = [
    for (final id in kStoreProductIds)
      if (!guide.contains('`$id`') || !review.contains(id)) id,
  ];
  _check(
    missing.isEmpty,
    '${kStoreProductIds.length} ürün kimliği kılavuzda ve inceleme notunda',
    'RELEASE.md veya DECLARATIONS.md içinde eksik ürün: ${missing.join(', ')}',
  );

  // Gizlilik
  _check(
    File('web/privacy.html').existsSync() && _read('web/privacy.html') == buildPrivacyHtml(_read),
    'Gizlilik sayfası uygulamadaki metinle aynı',
    'web/privacy.html eski: dart run tool/make_privacy.dart',
  );
  _check(
    _read('ios/Runner.xcodeproj/project.pbxproj').contains('PrivacyInfo.xcprivacy in Resources'),
    'iOS gizlilik bildirimi projeye bağlı',
    'PrivacyInfo.xcprivacy Xcode projesinde yok',
  );

  // Çeviri ve mağaza metinleri
  final keys = {for (final l in _langs) l: (jsonDecode(_read('lib/l10n/app_$l.arb')) as Map<String, Object?>).keys.where((k) => !k.startsWith('@')).toSet()};
  _check(
    _langs.every((l) => keys[l]!.length == keys['en']!.length && keys[l]!.containsAll(keys['en']!)),
    'Beş dilde ${keys['en']!.length} metin',
    'ARB anahtarları eksik',
  );
  var texts = 0;
  for (final (store, limits) in const [('play', _play), ('ios', _ios)]) {
    final dirs = Directory('store/listing/$store').listSync().whereType<Directory>().toList();
    if (dirs.length != _langs.length) _errors.add('store/listing/$store: ${dirs.length} dil var, ${_langs.length} bekleniyor');
    for (final d in dirs) {
      for (final e in limits.entries) {
        final f = File('${d.path}/${e.key}.txt');
        if (!f.existsSync()) {
          _errors.add('Eksik mağaza metni: ${f.path}');
          continue;
        }
        final n = _read(f.path).trim().length;
        if (n == 0 || n > e.value) _errors.add('${f.path}: $n karakter (sınır ${e.value})');
        texts++;
      }
    }
  }
  _ok.add('$texts mağaza metni denetlendi');

  // Görseller
  var shots = 0;
  for (final l in _langs) {
    for (final s in _shots.entries) {
      final dir = Directory('store/screenshots/$l');
      final files = dir.existsSync() ? dir.listSync().whereType<File>().where((f) => f.uri.pathSegments.last.startsWith('${s.key}-')).toList() : <File>[];
      if (files.length < 4) _errors.add('store/screenshots/$l: ${s.key} için en az 4 görüntü gerekli (${files.length})');
      for (final f in files) {
        final info = img.findDecoderForData(f.readAsBytesSync())?.startDecode(f.readAsBytesSync());
        if (info?.width != s.value.$1 || info?.height != s.value.$2) _errors.add('${f.path}: ${info?.width} × ${info?.height}');
        shots++;
      }
    }
    final feature = File('store/screenshots/$l/feature-1024x500.png');
    final info = feature.existsSync() ? img.decodePng(feature.readAsBytesSync()) : null;
    if (info?.width != 1024 || info?.height != 500 || info!.numChannels != 3) _errors.add('${feature.path}: 1024 × 500, saydamsız PNG olmalı');
  }
  _ok.add('$shots ekran görüntüsü');
  final icon = img.decodePng(File('store/play/icon-512.png').readAsBytesSync())!;
  _check(icon.width == 512 && icon.height == 512, 'Play simgesi 512 × 512', 'Play simgesi ölçüsü yanlış');

  // Kaynakta kalan notlar
  final left = [
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>())
      if (f.path.endsWith('.dart') && RegExp(r'\b(TODO|FIXME|XXX)\b').hasMatch(f.readAsStringSync())) f.path,
  ];
  _check(left.isEmpty, 'Kaynakta TODO yok', 'TODO kalan dosyalar: ${left.join(', ')}');

  // Kişinin yapacakları
  if (!File('android/key.properties').existsSync()) _todo.add('Android yükleme anahtarı yok; AAB debug anahtarıyla imzalanır (RELEASE.md §2).');
  if (kSupportContact.isEmpty) _todo.add('kSupportContact boş; gizlilik metni mağaza sayfasındaki iletişime yönlendiriyor (RELEASE.md §1).');
  if (demoCatalog.info.isDemo) _todo.add('Yalnız demo renk kataloğu var; gerçek marka kodları için lisanslı tablo gerekir.');
  _todo
    ..add(
      '${kStoreProductIds.length} ürün (Pro ve ${designPacks.length} desen paketi) iki mağazada tanımlanmalı ve gerçek ödemeyle denenmeli (RELEASE.md §2, §4).',
    )
    ..add('iOS imzasız derlendi ve simülatörde denendi; imza için Apple hesabı, deneme için iPhone gerekir (RELEASE.md §3).')
    ..add('Ad/marka araması, gizlilik sayfasının adresi, fiziksel numune ve siyah beyaz baskı (RELEASE.md §1, §5, §6).');

  for (final s in _ok) {
    stdout.writeln('  tamam   $s');
  }
  for (final s in _errors) {
    stdout.writeln('  HATA    $s');
  }
  stdout.writeln('\nKişinin yapacakları:');
  for (final s in _todo) {
    stdout.writeln('  -  $s');
  }
  stdout.writeln(_errors.isEmpty ? '\nDepoda yayını engelleyen hata yok.' : '\n${_errors.length} hata.');
  exitCode = _errors.isEmpty ? 0 : 1;
}
