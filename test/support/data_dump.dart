// Veri dosyasındaki her şeyin okunabilir dökümü. Dosyayı yazan sürümün dökümü test verisiyle birlikte saklanır
// (tool/upgrade_fixture.dart); sonraki sürümlerin aynı dosyadan ne okuduğu onunla karşılaştırılır.
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanavella/app/app_controller.dart';
import 'package:kanavella/designs/catalog.dart';

Future<Map<String, Object?>> dumpData(AppController app) async {
  final repo = app.repo;
  final projects = <String, Object?>{};
  for (final p in await repo.listProjects()) {
    final source = await repo.getSource(p.id), full = await repo.getFullSource(p.id);
    projects[p.name] = {
      'project': p.toJson(),
      'revisions': [for (final id in p.revisionIds) (await repo.getRevision(id))?.toJson()],
      'checkpoints': [for (final c in await repo.listCheckpoints(p.id)) c.toJson()],
      'view': (await repo.getView(p.id)).toJson(),
      'source': source == null ? null : base64Encode(source),
      'fullSource': full == null ? null : base64Encode(full),
    };
  }
  return (_short({
    'projects': projects,
    'inventory': [for (final e in app.inventory) e.toJson()],
    'settings': {
      'locale': app.locale?.languageCode,
      'theme': app.themeMode.name,
      'unit': app.unit.name,
      'isPro': app.isPro,
      'calibration': app.calibration.toJson(),
      'stitchesPerHour': app.stitchesPerHour,
      'keepScreenOn': app.keepScreenOn,
      'ownColors': app.ownColors,
      'packs': [
        for (final p in designPacks)
          if (app.ownsPack(p)) p.productId,
      ],
    },
  }) as Map).cast<String, Object?>();
}

/// Uzun metinler (ızgara, fotoğraf) uzunluk ve özetle yazılır; döküm okunur kalır.
Object? _short(Object? v) => switch (v) {
  Map() => {for (final e in v.entries) '${e.key}': _short(e.value)},
  List() => [for (final e in v) _short(e)],
  String() when v.length > 80 => '${v.length}:${sha256.convert(utf8.encode(v)).toString().substring(0, 16)}',
  _ => v,
};

/// [expected] içindeki her değer [actual] içinde aynı olmalı. [actual]'da fazladan alan olabilir (yeni sürümün alanları).
void expectContains(Object? actual, Object? expected, [String path = '']) {
  if (expected is Map) {
    expect(actual, isA<Map<Object?, Object?>>(), reason: path);
    for (final e in expected.entries) {
      expect((actual! as Map).containsKey(e.key) || e.value == null, isTrue, reason: '$path/${e.key} yok');
      expectContains((actual as Map)[e.key], e.value, '$path/${e.key}');
    }
  } else if (expected is List) {
    expect(actual, isA<List<Object?>>().having((l) => l.length, 'uzunluk', expected.length), reason: path);
    for (var i = 0; i < expected.length; i++) {
      expectContains((actual! as List)[i], expected[i], '$path[$i]');
    }
  } else {
    expect(actual, expected, reason: path);
  }
}
