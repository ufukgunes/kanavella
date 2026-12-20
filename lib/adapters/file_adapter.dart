import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';

class PickedFile {
  const PickedFile(this.name, this.bytes);
  final String name;
  final Uint8List bytes;
}

/// Yerel seçici, kaydetme ve paylaşma. Paylaşımı her zaman kullanıcı başlatır.
class FileAdapter {
  const FileAdapter();

  Future<PickedFile?> pickImage() => _pick(type: FileType.image);

  Future<PickedFile?> pickBackup() => _pick(type: FileType.any);

  Future<PickedFile?> pickCsv() => _pick(type: kIsWeb ? FileType.custom : FileType.any, extensions: kIsWeb ? const ['csv', 'txt'] : null);

  Future<PickedFile?> _pick({required FileType type, List<String>? extensions}) async {
    final f = await FilePicker.pickFile(type: type, allowedExtensions: extensions);
    if (f == null) return null;
    final bytes = await f.readAsBytes();
    return PickedFile(f.name, bytes);
  }

  /// Dosyayı cihaza kaydeder (web'de indirme). Kaydedildiyse true.
  Future<bool> save(Uint8List bytes, String fileName, String mimeType) async {
    final uri = await FilePicker.saveFile(fileName: fileName, bytes: bytes, mimeType: mimeType);
    return uri != null || kIsWeb;
  }

  /// Sistem paylaşım sayfası. Web'de desteklenmiyorsa kaydetmeye düşer.
  Future<void> share(Uint8List bytes, String fileName, String mimeType) async {
    if (kIsWeb) {
      await save(bytes, fileName, mimeType);
      return;
    }
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(bytes, mimeType: mimeType, name: fileName)],
        fileNameOverrides: [fileName],
      ),
    );
  }
}

/// Dosya adı için güvenli metin.
String safeFileName(String name) {
  final s = name.trim().replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1F]'), '_');
  return s.isEmpty ? 'kanavella' : (s.length > 60 ? s.substring(0, 60) : s);
}
