/// Kanavella özgün piksel fontu. Gövde 9 satır: 0–6 büyük harf yüksekliği,
/// 2–6 küçük harf x-yüksekliği, 7–8 kuyruk. Büyük harf aksanları gövdenin üstündeki
/// 2 ek satıra, küçük harf aksanları gövdenin 0–1 satırlarına yerleşir.
library;

const int kGlyphBodyRows = 9;
const int kAccentRows = 2;
const int kGlyphRows = kAccentRows + kGlyphBodyRows;

const Map<String, List<String>> _base = {
  'A': ['.###.', '#...#', '#...#', '#####', '#...#', '#...#', '#...#'],
  'B': ['####.', '#...#', '#...#', '####.', '#...#', '#...#', '####.'],
  'C': ['.###.', '#...#', '#....', '#....', '#....', '#...#', '.###.'],
  'D': ['####.', '#...#', '#...#', '#...#', '#...#', '#...#', '####.'],
  'E': ['#####', '#....', '#....', '####.', '#....', '#....', '#####'],
  'F': ['#####', '#....', '#....', '####.', '#....', '#....', '#....'],
  'G': ['.###.', '#...#', '#....', '#.###', '#...#', '#...#', '.####'],
  'H': ['#...#', '#...#', '#...#', '#####', '#...#', '#...#', '#...#'],
  'I': ['###', '.#.', '.#.', '.#.', '.#.', '.#.', '###'],
  'J': ['..###', '...#.', '...#.', '...#.', '#..#.', '#..#.', '.##..'],
  'K': ['#...#', '#..#.', '#.#..', '##...', '#.#..', '#..#.', '#...#'],
  'L': ['#....', '#....', '#....', '#....', '#....', '#....', '#####'],
  'M': ['#...#', '##.##', '#.#.#', '#.#.#', '#...#', '#...#', '#...#'],
  'N': ['#...#', '#...#', '##..#', '#.#.#', '#..##', '#...#', '#...#'],
  'O': ['.###.', '#...#', '#...#', '#...#', '#...#', '#...#', '.###.'],
  'P': ['####.', '#...#', '#...#', '####.', '#....', '#....', '#....'],
  'Q': ['.###.', '#...#', '#...#', '#...#', '#.#.#', '#..#.', '.##.#'],
  'R': ['####.', '#...#', '#...#', '####.', '#.#..', '#..#.', '#...#'],
  'S': ['.####', '#....', '#....', '.###.', '....#', '....#', '####.'],
  'T': ['#####', '..#..', '..#..', '..#..', '..#..', '..#..', '..#..'],
  'U': ['#...#', '#...#', '#...#', '#...#', '#...#', '#...#', '.###.'],
  'V': ['#...#', '#...#', '#...#', '#...#', '#...#', '.#.#.', '..#..'],
  'W': ['#...#', '#...#', '#...#', '#.#.#', '#.#.#', '#.#.#', '.#.#.'],
  'X': ['#...#', '#...#', '.#.#.', '..#..', '.#.#.', '#...#', '#...#'],
  'Y': ['#...#', '#...#', '.#.#.', '..#..', '..#..', '..#..', '..#..'],
  'Z': ['#####', '....#', '...#.', '..#..', '.#...', '#....', '#####'],
  'a': ['.....', '.....', '.###.', '....#', '.####', '#...#', '.####'],
  'b': ['#....', '#....', '####.', '#...#', '#...#', '#...#', '####.'],
  'c': ['.....', '.....', '.###.', '#....', '#....', '#....', '.###.'],
  'd': ['....#', '....#', '.####', '#...#', '#...#', '#...#', '.####'],
  'e': ['.....', '.....', '.###.', '#...#', '#####', '#....', '.###.'],
  'f': ['..##', '.#..', '####', '.#..', '.#..', '.#..', '.#..'],
  'g': ['.....', '.....', '.####', '#...#', '#...#', '#...#', '.####', '....#', '.###.'],
  'h': ['#....', '#....', '####.', '#...#', '#...#', '#...#', '#...#'],
  'i': ['.#.', '...', '##.', '.#.', '.#.', '.#.', '###'],
  'ı': ['...', '...', '##.', '.#.', '.#.', '.#.', '###'],
  'j': ['...#', '....', '..##', '...#', '...#', '...#', '...#', '#..#', '.##.'],
  'k': ['#....', '#....', '#..#.', '#.#..', '##...', '#.#..', '#..#.'],
  'l': ['##.', '.#.', '.#.', '.#.', '.#.', '.#.', '###'],
  'm': ['.....', '.....', '##.#.', '#.#.#', '#.#.#', '#.#.#', '#.#.#'],
  'n': ['.....', '.....', '####.', '#...#', '#...#', '#...#', '#...#'],
  'o': ['.....', '.....', '.###.', '#...#', '#...#', '#...#', '.###.'],
  'p': ['.....', '.....', '####.', '#...#', '#...#', '#...#', '####.', '#....', '#....'],
  'q': ['.....', '.....', '.####', '#...#', '#...#', '#...#', '.####', '....#', '....#'],
  'r': ['.....', '.....', '#.##.', '##..#', '#....', '#....', '#....'],
  's': ['.....', '.....', '.####', '#....', '.###.', '....#', '####.'],
  't': ['.#..', '.#..', '####', '.#..', '.#..', '.#..', '..##'],
  'u': ['.....', '.....', '#...#', '#...#', '#...#', '#...#', '.####'],
  'v': ['.....', '.....', '#...#', '#...#', '#...#', '.#.#.', '..#..'],
  'w': ['.....', '.....', '#...#', '#...#', '#.#.#', '#.#.#', '.#.#.'],
  'x': ['.....', '.....', '#...#', '.#.#.', '..#..', '.#.#.', '#...#'],
  'y': ['.....', '.....', '#...#', '#...#', '#...#', '#...#', '.####', '....#', '.###.'],
  'z': ['.....', '.....', '#####', '...#.', '..#..', '.#...', '#####'],
  'ß': ['.###.', '#...#', '#..#.', '#.#..', '#..#.', '#...#', '#.##.'],
  '0': ['.###.', '#...#', '#..##', '#.#.#', '##..#', '#...#', '.###.'],
  '1': ['.#.', '##.', '.#.', '.#.', '.#.', '.#.', '###'],
  '2': ['.###.', '#...#', '....#', '...#.', '..#..', '.#...', '#####'],
  '3': ['####.', '....#', '....#', '.###.', '....#', '....#', '####.'],
  '4': ['...#.', '..##.', '.#.#.', '#..#.', '#####', '...#.', '...#.'],
  '5': ['#####', '#....', '####.', '....#', '....#', '#...#', '.###.'],
  '6': ['.###.', '#....', '#....', '####.', '#...#', '#...#', '.###.'],
  '7': ['#####', '....#', '...#.', '..#..', '.#...', '.#...', '.#...'],
  '8': ['.###.', '#...#', '#...#', '.###.', '#...#', '#...#', '.###.'],
  '9': ['.###.', '#...#', '#...#', '.####', '....#', '....#', '.###.'],
  '.': ['.', '.', '.', '.', '.', '.', '#'],
  ',': ['..', '..', '..', '..', '..', '.#', '.#', '#.'],
  ':': ['.', '.', '#', '.', '.', '#', '.'],
  ';': ['..', '..', '.#', '..', '..', '.#', '.#', '#.'],
  '·': ['.', '.', '.', '#', '.', '.', '.'],
  '-': ['...', '...', '...', '###', '...', '...', '...'],
  '–': ['....', '....', '....', '####', '....', '....', '....'],
  '/': ['..#', '..#', '.#.', '.#.', '.#.', '#..', '#..'],
  "'": ['#', '#', '.', '.', '.', '.', '.'],
  '’': ['#', '#', '.', '.', '.', '.', '.'],
  '"': ['#.#', '#.#', '...', '...', '...', '...', '...'],
  '!': ['#', '#', '#', '#', '#', '.', '#'],
  '¡': ['#', '.', '#', '#', '#', '#', '#'],
  '?': ['.###.', '#...#', '....#', '...#.', '..#..', '.....', '..#..'],
  '¿': ['..#..', '.....', '..#..', '.#...', '#....', '#...#', '.###.'],
  '&': ['.##..', '#..#.', '#.#..', '.#...', '#.#.#', '#..#.', '.##.#'],
  '+': ['.....', '..#..', '..#..', '#####', '..#..', '..#..', '.....'],
  '(': ['.#', '#.', '#.', '#.', '#.', '#.', '.#'],
  ')': ['#.', '.#', '.#', '.#', '.#', '.#', '#.'],
  '♥': ['.....', '##.##', '#####', '#####', '.###.', '..#..', '.....'],
  '*': ['.....', '#.#.#', '.###.', '#####', '.###.', '#.#.#', '.....'],
};

enum _AccentPos { above, below }

const Map<String, List<String>> _accents = {
  'acute': ['..#', '.#.'],
  'grave': ['#..', '.#.'],
  'circ': ['.#.', '#.#'],
  'tilde': ['.##.#', '#.##.'],
  'diaer': ['#.#', '...'],
  'dot': ['#', '.'],
  'breve': ['#...#', '.###.'],
  'cedilla': ['.#.', '##.'],
};

const Map<String, (String, String)> _composed = {
  'Ç': ('C', 'cedilla'),
  'ç': ('c', 'cedilla'),
  'Ş': ('S', 'cedilla'),
  'ş': ('s', 'cedilla'),
  'Ğ': ('G', 'breve'),
  'ğ': ('g', 'breve'),
  'İ': ('I', 'dot'),
  'Ö': ('O', 'diaer'),
  'ö': ('o', 'diaer'),
  'Ü': ('U', 'diaer'),
  'ü': ('u', 'diaer'),
  'Ä': ('A', 'diaer'),
  'ä': ('a', 'diaer'),
  'Ë': ('E', 'diaer'),
  'ë': ('e', 'diaer'),
  'Ï': ('I', 'diaer'),
  'ï': ('ı', 'diaer'),
  'Á': ('A', 'acute'),
  'á': ('a', 'acute'),
  'É': ('E', 'acute'),
  'é': ('e', 'acute'),
  'Í': ('I', 'acute'),
  'í': ('ı', 'acute'),
  'Ó': ('O', 'acute'),
  'ó': ('o', 'acute'),
  'Ú': ('U', 'acute'),
  'ú': ('u', 'acute'),
  'À': ('A', 'grave'),
  'à': ('a', 'grave'),
  'È': ('E', 'grave'),
  'è': ('e', 'grave'),
  'Ù': ('U', 'grave'),
  'ù': ('u', 'grave'),
  'Â': ('A', 'circ'),
  'â': ('a', 'circ'),
  'Ê': ('E', 'circ'),
  'ê': ('e', 'circ'),
  'Î': ('I', 'circ'),
  'î': ('ı', 'circ'),
  'Ô': ('O', 'circ'),
  'ô': ('o', 'circ'),
  'Û': ('U', 'circ'),
  'û': ('u', 'circ'),
  'Ã': ('A', 'tilde'),
  'ã': ('a', 'tilde'),
  'Õ': ('O', 'tilde'),
  'õ': ('o', 'tilde'),
  'Ñ': ('N', 'tilde'),
  'ñ': ('n', 'tilde'),
};

/// Bir glifin piksel bitmap'i: [kGlyphRows] satır, [width] sütun.
class Glyph {
  Glyph(this.width, this.rows);
  final int width;
  final List<List<bool>> rows;
  bool at(int x, int y) => rows[y][x];
}

const int kSpaceWidth = 3;

bool _isUpperBase(String base) {
  // Büyük harf ve rakam gövdesinde 0–1 satırları doludur; aksan ek satırlara gider.
  final g = _base[base]!;
  return g[0].contains('#') || g[1].contains('#');
}

Glyph? glyphFor(String ch) {
  if (ch == ' ') {
    return Glyph(kSpaceWidth, List.generate(kGlyphRows, (_) => List.filled(kSpaceWidth, false)));
  }
  String base = ch;
  String? accent;
  final comp = _composed[ch];
  if (comp != null) {
    base = comp.$1;
    accent = comp.$2;
  }
  final b = _base[base];
  if (b == null) return null;
  var width = b[0].length;
  List<String>? acc;
  if (accent != null) {
    acc = _accents[accent]!;
    if (acc[0].length > width) width = acc[0].length;
  }
  final rows = List.generate(kGlyphRows, (_) => List.filled(width, false));
  final bx = (width - b[0].length) ~/ 2;
  for (var r = 0; r < b.length; r++) {
    for (var c = 0; c < b[r].length; c++) {
      if (b[r][c] == '#') rows[kAccentRows + r][bx + c] = true;
    }
  }
  if (acc != null) {
    final pos = accent == 'cedilla' ? _AccentPos.below : _AccentPos.above;
    final ax = (width - acc[0].length) ~/ 2;
    int top;
    if (pos == _AccentPos.below) {
      top = kAccentRows + 7;
    } else if (_isUpperBase(base)) {
      top = 0;
    } else {
      top = kAccentRows;
    }
    for (var r = 0; r < acc.length; r++) {
      for (var c = 0; c < acc[r].length; c++) {
        if (acc[r][c] == '#') rows[top + r][ax + c] = true;
      }
    }
  }
  return Glyph(width, rows);
}

/// Metindeki desteklenmeyen karakterler (sessizce düşürülmez).
List<String> unsupportedChars(String text) {
  final out = <String>{};
  for (final rune in text.runes) {
    final ch = String.fromCharCode(rune);
    if (ch == '\n') continue;
    if (glyphFor(ch) == null) out.add(ch);
  }
  return out.toList();
}

/// Bir satırı piksel maskesine çizer. Boş üst ve alt satırlar kırpılır.
class TextBitmap {
  TextBitmap(this.width, this.height, this.bits);
  final int width;
  final int height;
  final List<bool> bits;
  bool at(int x, int y) => bits[y * width + x];
}

TextBitmap renderLine(String text, {int scale = 1, int letterSpacing = 1}) {
  final glyphs = <Glyph>[];
  for (final rune in text.runes) {
    final g = glyphFor(String.fromCharCode(rune));
    if (g == null) {
      throw ArgumentError('Desteklenmeyen karakter: ${String.fromCharCode(rune)}');
    }
    glyphs.add(g);
  }
  if (glyphs.isEmpty) return TextBitmap(0, 0, const []);
  var w = 0;
  for (var i = 0; i < glyphs.length; i++) {
    w += glyphs[i].width;
    if (i < glyphs.length - 1) w += letterSpacing;
  }
  var top = kGlyphRows, bottom = -1;
  for (final g in glyphs) {
    for (var r = 0; r < kGlyphRows; r++) {
      if (g.rows[r].any((v) => v)) {
        if (r < top) top = r;
        if (r > bottom) bottom = r;
      }
    }
  }
  if (bottom < 0) {
    top = kAccentRows;
    bottom = kAccentRows + 6;
  }
  // Büyük harf satırları her zaman dahil: hizalama tutarlı kalsın.
  if (top > kAccentRows) top = kAccentRows;
  if (bottom < kAccentRows + 6) bottom = kAccentRows + 6;
  final h = bottom - top + 1;
  final bits = List<bool>.filled(w * h * scale * scale, false);
  final sw = w * scale;
  var x0 = 0;
  for (var i = 0; i < glyphs.length; i++) {
    final g = glyphs[i];
    for (var r = top; r <= bottom; r++) {
      for (var c = 0; c < g.width; c++) {
        if (!g.rows[r][c]) continue;
        for (var dy = 0; dy < scale; dy++) {
          for (var dx = 0; dx < scale; dx++) {
            bits[((r - top) * scale + dy) * sw + (x0 + c) * scale + dx] = true;
          }
        }
      }
    }
    x0 += g.width + letterSpacing;
  }
  return TextBitmap(sw, h * scale, bits);
}
