import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:sembast/sembast_io.dart';

/// Uygulama özel alanında veritabanı. Kaynak görseller de burada tutulur.
/// İkinci değer: okunamayan dosya kenara ayrılıp boş başlandıysa true.
Future<(Database, bool)> openAppDatabase() async {
  final dir = await getApplicationSupportDirectory();
  await dir.create(recursive: true);
  return openDatabaseFile('${dir.path}${Platform.pathSeparator}kanavella.db');
}

/// Veritabanı kütüphanesi ilk satırı (başlık) bozuk dosyayı sessizce silip boş başlar. Kullanıcının
/// verisi silinmesin diye böyle bir dosya önce "-damaged-" ve zaman ekiyle kenara taşınır.
Future<(Database, bool)> openDatabaseFile(String path) async {
  final file = File(path);
  final damaged = await file.exists() && await file.length() > 0 && !await _hasHeader(file);
  if (damaged) await file.rename('$path-damaged-${DateTime.now().millisecondsSinceEpoch}');
  return (await databaseFactoryIo.openDatabase(path), damaged);
}

Future<bool> _hasHeader(File file) async {
  final raf = await file.open();
  try {
    // Başlık tek kısa JSON satırıdır.
    final head = await raf.read(4096);
    final end = head.indexOf(10);
    final v = jsonDecode(utf8.decode(end < 0 ? head : head.sublist(0, end)));
    return v is Map && v['version'] is int && v['sembast'] != null;
  } on FormatException {
    return false;
  } finally {
    await raf.close();
  }
}

/// Diske yazma/okuma hatası mı (ör. depolama dolu)?
bool isStorageError(Object e) => e is FileSystemException || e is DatabaseException;

const bool kIsBrowserStorage = false;
