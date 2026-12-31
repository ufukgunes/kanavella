import 'csv_import.dart' show parseHexColor;

/// Listede olmayan kod; adı ve rengi yanına yazılmışsa onlarla birlikte.
typedef NewCode = ({String code, String name, int? rgb});

/// Yazılan veya yapıştırılan iplik kodları (şartname §13 E23).
class ThreadCodes {
  const ThreadCodes(this.found, this.unknown);

  /// Listede bulunan kodlar, listedeki yazılışıyla.
  final List<String> found;
  final List<NewCode> unknown;
}

final _code = RegExp(r'^(\D*)0*(\d+)(\D*)$');
final _digit = RegExp(r'\d');

/// Önek, sayı ve sonek; "K001" ile "k1" aynıdır.
(String, int, String)? _parts(String code) {
  final m = _code.firstMatch(code.toUpperCase());
  final n = m == null ? null : int.tryParse(m[2]!);
  return n == null ? null : (m![1]!, n, m[3]!);
}

/// Altı haneli "#RRGGBB"; "#310" gibi kısa yazım renk değil, koddur.
int? _color(String s) => s.startsWith('#') && s.length == 7 ? parseHexColor(s) : null;

/// Serbest yazılmış kod listesini çözer: boşluk, virgül, noktalı virgül veya satırla ayrılmış kodlar, "K004-K010"
/// aralıkları, "kod ad #RRGGBB" ve tablodan (sekmeyle) yapıştırılan satırlar. Büyük/küçük harf ve baştaki sıfır farkı
/// önemsizdir; baştaki sıfırın ayırdığı iki kod varsa ("01" ve "1") yalnız aynen yazılan bulunur. [brand] sözcüğü kod
/// sayılmaz.
ThreadCodes readThreadCodes(String text, Iterable<String> known, {String brand = ''}) {
  final exact = <String, String>{}, loose = <(String, int, String), List<String>>{};
  for (final c in known) {
    exact[c.toUpperCase()] = c;
    if (_parts(c) case final p?) (loose[p] ??= []).add(c);
  }
  String? find(String token) {
    if (exact[token.toUpperCase()] case final c?) return c;
    final same = loose[_parts(token)];
    return same != null && same.length == 1 ? same.single : null;
  }

  Iterable<String> range(String token) {
    for (var i = 1; i < token.length - 1; i++) {
      if (!'-–—'.contains(token[i])) continue;
      final a = _parts(token.substring(0, i)), b = _parts(token.substring(i + 1));
      // "K004-10" da yazılabilir: ikinci ucun öneki boşsa ilkininkidir.
      if (a == null || b == null || a.$3.isNotEmpty || b.$3.isNotEmpty || (b.$1.isNotEmpty && b.$1 != a.$1)) continue;
      final hits = [
        for (final MapEntry(key: (prefix, n, suffix), value: codes) in loose.entries)
          if (prefix == a.$1 && suffix.isEmpty && n >= a.$2 && n <= b.$2) ...codes,
      ];
      if (hits.isNotEmpty) return hits;
    }
    return const [];
  }

  final found = <String>{}, unknown = <String, NewCode>{};

  /// Tablo satırı: renk hücresi varsa ilk hücre kod (markadan sonra), aradakiler addır; adın içindeki sayı kod sanılmaz.
  bool row(String line) {
    final cells = [
      for (final c in line.split('\t'))
        if (c.trim() case final v when v.isNotEmpty && v.toUpperCase() != brand.toUpperCase()) v,
    ];
    final at = cells.indexWhere((c) => _color(c) != null);
    if (at < 1) return false;
    final code = cells.first.replaceAll('|', ' ');
    if (find(code) case final c?) {
      found.add(c);
    } else {
      unknown.putIfAbsent(code.toUpperCase(), () => (code: code, name: cells.sublist(1, at).join(' '), rgb: _color(cells[at])));
    }
    return true;
  }

  final skip = {for (final w in brand.toUpperCase().split(RegExp(r'\s+'))) w};
  final parts = [
    for (final line in text.split(RegExp(r'[\r\n]+')))
      if (!row(line))
        ...line
            .replaceFirst(RegExp(r'^\s*[-–—•*]+\s+'), '') // madde işareti
            .replaceAllMapped(RegExp(r'(\S) +[-–—] +(?=\S)'), (m) => '${m[1]}-') // "K004 - K010"
            .split(RegExp('[,;]+')),
  ];
  for (final part in parts) {
    // Ad ve renk kendinden önceki koda aittir. Bilinen kodda null kalır: adı ve rengi zaten listededir.
    var after = false;
    String? open;
    for (final raw in part.split(RegExp(r'\s+'))) {
      var token = raw.replaceAll(RegExp(r'''^[("'\[|]+|[)"'\].:|]+$'''), '').replaceAll('|', ' ');
      if (after ? _color(token) : null case final rgb?) {
        if (unknown[open] case final u?) unknown[open!] = (code: u.code, name: u.name, rgb: rgb);
        continue;
      }
      token = token.replaceFirst('#', '');
      if (token.isEmpty) continue;
      final hits = switch (find(token)) {
        final c? => [c],
        null => range(token),
      };
      if (hits.isNotEmpty) {
        found.addAll(hits);
        (after, open) = (true, null);
        continue;
      }
      if (skip.contains(token.toUpperCase())) continue;
      if (after && !_digit.hasMatch(token)) {
        if (unknown[open] case final u?) unknown[open!] = (code: u.code, name: '${u.name} $token'.trim(), rgb: u.rgb);
        continue;
      }
      (after, open) = (true, token.toUpperCase());
      unknown.putIfAbsent(open, () => (code: token, name: '', rgb: null));
    }
  }
  return ThreadCodes([...found], [...unknown.values]);
}
