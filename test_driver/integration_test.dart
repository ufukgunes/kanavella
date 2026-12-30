import 'dart:convert';
import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

// integration_test/ altındaki testlerin sürücüsü. Ölçüm sonuçları build/ altına,
// ekran görüntüleri build/screenshots/ altına yazılır; testin 'files' altında gönderdiği dosyalar da build/ altına açılır.
Future<void> main() => integrationDriver(
  onScreenshot: (name, bytes, [args]) async {
    final f = File('build/screenshots/$name.png');
    f.parent.createSync(recursive: true);
    f.writeAsBytesSync(bytes);
    return true;
  },
  responseDataCallback: (data) async {
    final files = data?.remove('files') as Map<String, dynamic>? ?? const {};
    for (final MapEntry(key: path, value: bytes) in files.entries) {
      File('build/$path')
        ..parent.createSync(recursive: true)
        ..writeAsBytesSync(base64Decode(bytes as String));
    }
    await writeResponseData(data);
  },
);
