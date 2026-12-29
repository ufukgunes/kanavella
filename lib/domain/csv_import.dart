import 'dart:convert';

import 'inventory.dart';

/// CSV şeması: brand, code, name, hex, lengthM, strands, unitPrice, currency.
/// Kodlar metindir; baştaki sıfırlar korunur. Anahtar marka + kod.
const List<String> kCsvColumns = ['brand', 'code', 'name', 'hex', 'lengthM', 'strands', 'unitPrice', 'currency'];

enum CsvRowError { missingBrand, missingCode, badColor, badNumber, duplicate, columnCount }

class CsvRowIssue {
  const CsvRowIssue(this.line, this.error, [this.value]);
  final int line;
  final CsvRowError error;
  final String? value;
}

class CsvImportPreview {
  CsvImportPreview({required this.entries, required this.issues, this.headerError, this.updates = 0});
  final List<InventoryEntry> entries;
  final List<CsvRowIssue> issues;

  /// Listede zaten bulunan (marka + kod) ve içe aktarınca güncellenecek satır sayısı.
  final int updates;

  /// Başlık satırı eksik veya hatalıysa beklenmeyen sütun adı.
  final String? headerError;
  bool get ok => headerError == null;
}

/// CSV baytlarını metne çevirir. UTF-8 değilse elektronik tablo programlarının Batı Avrupa
/// kodlaması varsayılır; [turkish] ise ğ, ı, ş, İ, Ğ, Ş o kodlamanın Türkçe karşılığıyla okunur.
String decodeCsvBytes(List<int> bytes, {bool turkish = false}) {
  try {
    return utf8.decode(bytes);
  } on FormatException {
    const tr = {0xD0: 0x11E, 0xDD: 0x130, 0xDE: 0x15E, 0xF0: 0x11F, 0xFD: 0x131, 0xFE: 0x15F};
    return String.fromCharCodes([for (final b in bytes) b == 0x80 ? 0x20AC : (turkish ? tr[b] ?? b : b)]);
  }
}

/// RFC 4180 uyumlu basit CSV ayrıştırıcı (tırnaklı alanlar, kaçışlı tırnak, ; veya , ayırıcı).
List<List<String>> parseCsv(String text) => [for (final r in parseCsvLines(text)) r.$2];

/// [parseCsv] gibi; her kaydın dosyada başladığı satır numarasıyla (1'den) birlikte.
List<(int, List<String>)> parseCsvLines(String text) {
  final rows = <(int, List<String>)>[];
  var line = 1, start = 1;
  if (text.startsWith('\uFEFF')) text = text.substring(1);
  final firstLine = text.split('\n').first;
  final sep = firstLine.split(';').length > firstLine.split(',').length ? ';' : ',';
  var field = StringBuffer();
  var row = <String>[];
  var inQuotes = false;
  for (var i = 0; i < text.length; i++) {
    final ch = text[i];
    if (inQuotes) {
      if (ch == '"') {
        if (i + 1 < text.length && text[i + 1] == '"') {
          field.write('"');
          i++;
        } else {
          inQuotes = false;
        }
      } else {
        if (ch == '\n') line++;
        field.write(ch);
      }
      continue;
    }
    if (ch == '"') {
      inQuotes = true;
    } else if (ch == sep) {
      row.add(field.toString());
      field = StringBuffer();
    } else if (ch == '\n' || ch == '\r') {
      if (ch == '\r' && i + 1 < text.length && text[i + 1] == '\n') i++;
      row.add(field.toString());
      field = StringBuffer();
      if (row.any((c) => c.trim().isNotEmpty)) rows.add((start, row));
      row = <String>[];
      start = ++line;
    } else {
      field.write(ch);
    }
  }
  row.add(field.toString());
  if (row.any((c) => c.trim().isNotEmpty)) rows.add((start, row));
  return rows;
}

int? parseHexColor(String s) {
  var v = s.trim();
  if (v.startsWith('#')) v = v.substring(1);
  if (v.length == 3) v = v.split('').map((c) => '$c$c').join();
  // Yalnız onaltılık rakamlar: int.tryParse "+1234F" ve "-12345" gibi işaretli değerleri de kabul eder.
  if (!RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(v)) return null;
  return int.parse(v, radix: 16);
}

double? _num(String s) {
  final t = s.trim().replaceAll(',', '.');
  if (t.isEmpty) return null;
  return double.tryParse(t);
}

CsvImportPreview previewCsv(String text, {Set<String> existingKeys = const {}}) {
  final rows = parseCsvLines(text);
  if (rows.isEmpty) return CsvImportPreview(entries: const [], issues: const [], headerError: '');
  // Sütun adında büyük/küçük harf farkı önemsizdir (tablo programları ilk harfi büyütür).
  final header = [for (final h in rows.first.$2) h.trim().toLowerCase()];
  final idx = <String, int>{};
  for (final name in kCsvColumns) {
    final i = header.indexOf(name.toLowerCase());
    if (i >= 0) idx[name] = i;
  }
  for (final req in ['brand', 'code', 'hex']) {
    if (!idx.containsKey(req)) return CsvImportPreview(entries: const [], issues: const [], headerError: req);
  }
  String col(List<String> r, String name) {
    final i = idx[name];
    if (i == null || i >= r.length) return '';
    return r[i];
  }

  final entries = <InventoryEntry>[];
  final issues = <CsvRowIssue>[];
  final seen = <String>{};
  for (var li = 1; li < rows.length; li++) {
    final (line, r) = rows[li];
    final brand = col(r, 'brand').trim();
    final code = col(r, 'code').trim(); // metin: baştaki sıfırlar korunur
    if (brand.isEmpty) {
      issues.add(CsvRowIssue(line, CsvRowError.missingBrand));
      continue;
    }
    if (code.isEmpty) {
      issues.add(CsvRowIssue(line, CsvRowError.missingCode));
      continue;
    }
    final rgb = parseHexColor(col(r, 'hex'));
    if (rgb == null) {
      issues.add(CsvRowIssue(line, CsvRowError.badColor, col(r, 'hex')));
      continue;
    }
    final key = '$brand|$code';
    if (!seen.add(key)) {
      issues.add(CsvRowIssue(line, CsvRowError.duplicate, '$brand $code'));
      continue;
    }
    final lengthRaw = col(r, 'lengthM'), strandsRaw = col(r, 'strands'), priceRaw = col(r, 'unitPrice');
    final length = _num(lengthRaw), strands = _num(strandsRaw), price = _num(priceRaw);
    // Metraj ve tel sıfırdan büyük, fiyat eksi olmayan, sonlu bir sayı olmalı.
    bool bad(String raw, double? v, {bool zeroOk = false}) => raw.trim().isNotEmpty && (v == null || !v.isFinite || v < 0 || (v == 0 && !zeroOk));
    if (bad(lengthRaw, length) || bad(strandsRaw, strands) || bad(priceRaw, price, zeroOk: true)) {
      issues.add(CsvRowIssue(line, CsvRowError.badNumber));
      continue;
    }
    final currency = col(r, 'currency').trim();
    entries.add(
      InventoryEntry(
        brand: brand,
        code: code,
        name: col(r, 'name').trim(),
        rgb: rgb,
        owned: true,
        skeinLengthM: length,
        skeinStrands: strands?.round(),
        // Tel sayısı boşsa çile kapasitesi bilinmiyor sayılır; yalnız açıkça 1 yazılırsa ayrılamayan iptir.
        separable: strands == null || strands.round() > 1,
        unitPrice: price,
        currency: currency.isEmpty ? null : currency,
      ),
    );
  }
  return CsvImportPreview(entries: entries, issues: issues, updates: entries.where((e) => existingKeys.contains(e.key)).length);
}

/// Alışveriş CSV'si (Pro).
String shoppingCsv(List<List<String>> rows) {
  String esc(String s) => (s.contains(',') || s.contains('"') || s.contains('\n')) ? '"${s.replaceAll('"', '""')}"' : s;
  return rows.map((r) => r.map(esc).join(',')).join('\n');
}

/// Listede zaten olan kaydı CSV satırıyla günceller. CSV'de boş bırakılan alan eldeki değeri silmez;
/// stok miktarı ve "elimde var" işareti korunur ([owned] açıksa işaret eklenir).
InventoryEntry mergeCsvEntry(InventoryEntry prev, InventoryEntry csv, {required bool owned}) => InventoryEntry(
  brand: prev.brand,
  code: prev.code,
  name: csv.name.isEmpty ? prev.name : csv.name,
  rgb: csv.rgb ?? prev.rgb,
  owned: prev.owned || owned,
  stockMeters: prev.stockMeters,
  skeinLengthM: csv.skeinLengthM ?? prev.skeinLengthM,
  skeinStrands: csv.skeinStrands ?? prev.skeinStrands,
  separable: csv.skeinStrands == null ? prev.separable : csv.separable,
  unitPrice: csv.unitPrice ?? prev.unitPrice,
  currency: csv.currency ?? prev.currency,
);
