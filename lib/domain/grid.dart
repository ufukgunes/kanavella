import 'dart:typed_data';

/// Boş hücre kimliği. Palet indekslerinden ayrıdır.
const int kEmptyCell = 0xFFFF;

/// Maksimum palet boyu (kEmptyCell ile çakışmaması için).
const int kMaxPaletteSize = 4096;

/// Tamsayı ilmek koordinatlı desen ızgarası. Her hücre palet indeksi veya [kEmptyCell].
class PatternGrid {
  PatternGrid(this.width, this.height, [Uint16List? cells]) : cells = cells ?? (Uint16List(width * height)..fillRange(0, width * height, kEmptyCell)) {
    if (width <= 0 || height <= 0) {
      throw ArgumentError('Grid boyutu pozitif olmalı: ${width}x$height');
    }
    if (this.cells.length != width * height) {
      throw ArgumentError('Hücre sayısı boyutla uyuşmuyor');
    }
  }

  final int width;
  final int height;
  final Uint16List cells;

  int get length => cells.length;

  int index(int x, int y) => y * width + x;

  bool inBounds(int x, int y) => x >= 0 && y >= 0 && x < width && y < height;

  int at(int x, int y) => cells[y * width + x];

  void set(int x, int y, int value) => cells[y * width + x] = value;

  PatternGrid copy() => PatternGrid(width, height, Uint16List.fromList(cells));

  /// Boş olmayan hücre sayısı.
  int get stitchCount {
    var n = 0;
    for (final c in cells) {
      if (c != kEmptyCell) n++;
    }
    return n;
  }

  /// Palet indeksine göre ilmek sayıları.
  List<int> countsPerColor(int paletteLength) {
    final counts = List<int>.filled(paletteLength, 0);
    for (final c in cells) {
      if (c != kEmptyCell && c < paletteLength) counts[c]++;
    }
    return counts;
  }

  /// Tüm hücrelerin geçerli palet indeksi veya boş olduğunu doğrular.
  bool isValidFor(int paletteLength) {
    for (final c in cells) {
      if (c != kEmptyCell && c >= paletteLength) return false;
    }
    return true;
  }

  bool sameShape(PatternGrid other) => other.width == width && other.height == height;
}

/// Hücre başına tek bit. İlerleme, koruma ve elle düzenleme maskeleri için.
class BitMask {
  BitMask(this.length, [Uint8List? bytes]) : bytes = bytes ?? Uint8List((length + 7) >> 3) {
    if (this.bytes.length != (length + 7) >> 3) {
      throw ArgumentError('Bit maskesi uzunluğu uyuşmuyor');
    }
  }

  final int length;
  final Uint8List bytes;

  bool operator [](int i) => (bytes[i >> 3] & (1 << (i & 7))) != 0;

  void operator []=(int i, bool v) {
    if (v) {
      bytes[i >> 3] |= (1 << (i & 7));
    } else {
      bytes[i >> 3] &= ~(1 << (i & 7)) & 0xFF;
    }
  }

  int get countSet {
    var n = 0;
    for (final b in bytes) {
      var v = b;
      while (v != 0) {
        v &= v - 1;
        n++;
      }
    }
    return n;
  }

  bool get isEmpty {
    for (final b in bytes) {
      if (b != 0) return false;
    }
    return true;
  }

  void clear() => bytes.fillRange(0, bytes.length, 0);

  void addAll(BitMask other) {
    if (other.length != length) throw ArgumentError('Bit maskesi uzunluğu uyuşmuyor');
    for (var i = 0; i < bytes.length; i++) {
      bytes[i] |= other.bytes[i];
    }
  }

  BitMask copy() => BitMask(length, Uint8List.fromList(bytes));
}
