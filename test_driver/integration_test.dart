import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

// integration_test/ altındaki testlerin sürücüsü. Ölçüm sonuçları build/ altına,
// ekran görüntüleri build/screenshots/ altına yazılır.
Future<void> main() => integrationDriver(
  onScreenshot: (name, bytes, [args]) async {
    final f = File('build/screenshots/$name.png');
    f.parent.createSync(recursive: true);
    f.writeAsBytesSync(bytes);
    return true;
  },
);
