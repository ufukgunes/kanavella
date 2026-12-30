import 'dart:convert';
import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

// integration_test/ altındaki testlerin sürücüsü. Ölçüm sonuçları build/ altına yazılır; testin 'files' altında
// base64 olarak gönderdiği dosyalar (ekran görüntüsü, video) da oraya açılır.
Future<void> main() => integrationDriver(
  // Test başarısızsa son ekran görüntüleri asıl o zaman gerekir.
  writeResponseOnFailure: true,
  responseDataCallback: (data) async {
    final files = data?.remove('files') as Map<String, dynamic>? ?? const {};
    for (final MapEntry(key: path, value: bytes) in files.entries) {
      File('build/$path')
        ..parent.createSync(recursive: true)
        ..writeAsBytesSync(base64Decode(bytes as String));
    }
    // Ölçümü olmayan test önceki testin sonucunu silmesin.
    if (data != null && data.isNotEmpty) await writeResponseData(data);
  },
);
