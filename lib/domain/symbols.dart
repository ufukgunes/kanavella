/// Sembol seti. Tümü gömülü Noto Sans fontunda bulunan, siyah-beyaz baskıda
/// birbirinden ayırt edilebilen tek karakterler. Karışabilecek çiftler
/// (O/0, I/l/1, C/c, S/s, U/u, V/v, W/w, X/x, Z/z, P/p) çıkarıldı.
const List<String> kSingleSymbols = [
  // Büyük harfler (I ve O hariç)
  'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'J', 'K', 'L', 'M', 'N', 'P', 'Q',
  'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z',
  // Rakamlar (0 ve 1 hariç)
  '2', '3', '4', '5', '6', '7', '8', '9',
  // Büyük harflerden ayrılan küçük harfler
  'a', 'b', 'd', 'e', 'f', 'g', 'h', 'j', 'k', 'm', 'n', 'q', 'r', 't', 'y',
  // İşaretler
  '#', '%', '&', '@', '?', '!', '=', '+', '*', '/', '<', '>', r'$', '§', '~',
  '^', '÷', '×', '¶', '¤',
  // Yunan harfleri (Latin harflerine benzemeyenler)
  'Δ', 'Θ', 'Λ', 'Ξ', 'Π', 'Σ', 'Φ', 'Ψ', 'Ω', 'α', 'β', 'γ', 'δ', 'ε', 'ζ',
  'η', 'θ', 'λ', 'μ', 'ξ', 'π', 'σ', 'φ', 'ψ', 'ω',
];

/// İki karakterli kodlar için harf ve rakam alfabeleri.
const String _twoCharLetters = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
const String _twoCharDigits = '23456789';

/// [count] renk için kararlı semboller üretir. Tek glif seti yetmezse
/// tüm palet için iki karakterli kod kullanılır (karışık set yerine tutarlılık).
List<String> assignSymbols(int count) {
  if (count <= kSingleSymbols.length) {
    return kSingleSymbols.sublist(0, count);
  }
  final out = <String>[];
  for (var i = 0; i < count; i++) {
    final l = _twoCharLetters[i ~/ _twoCharDigits.length % _twoCharLetters.length];
    final d = _twoCharDigits[i % _twoCharDigits.length];
    out.add('$l$d');
  }
  if (out.toSet().length != out.length) {
    throw StateError('İki karakterli sembol alanı yetersiz: $count');
  }
  return out;
}

bool symbolsAreTwoChar(List<String> symbols) => symbols.any((s) => s.runes.length > 1);

/// Mükerrer veya boş sembol varsa hata mesajı listesi döner.
List<String> validateSymbols(List<String> symbols) {
  final errors = <String>[];
  final seen = <String>{};
  for (final s in symbols) {
    if (s.trim().isEmpty) errors.add('empty');
    if (!seen.add(s)) errors.add('duplicate:$s');
  }
  return errors;
}
