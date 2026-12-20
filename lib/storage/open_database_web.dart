import 'package:sembast_web/sembast_web.dart';

/// Tarayıcıda IndexedDB. Tarayıcı verisi silinirse projeler kaybolur; düzenli harici yedek önerilir.
Future<(Database, bool)> openAppDatabase() async => (await databaseFactoryWeb.openDatabase('kanavella'), false);

/// Tarayıcı depolama hatası mı (ör. kota dolu)?
bool isStorageError(Object e) => e is DatabaseException || '$e'.contains('QuotaExceeded');

const bool kIsBrowserStorage = true;
