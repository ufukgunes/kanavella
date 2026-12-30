import 'dart:math' as math;
import 'dart:typed_data';

import '../domain/progress_film.dart';

/// Piksel dikdörtgeni; sağ ve alt sınır dahil değildir.
typedef PixelRect = ({int left, int top, int right, int bottom});

/// Videodaki yerleşim: desen ortada, hemen altında isteğe bağlı yazı şeridi. Kalan yer kumaştır.
class FilmLayout {
  const FilmLayout._(this.cols, this.width, this.height, this.cell, this._left, this._top, this.caption);

  factory FilmLayout({required int cols, required int rows, required int width, required int height, bool caption = true}) {
    final margin = (width * 0.045).round();
    final strip = caption ? (width * 0.085).round() : 0;
    var cell = math.min((width - 2 * margin) / cols, (height - 2 * margin - strip) / rows);
    // Tam sayı hücrede bütün çarpılar aynı görünür; daha küçüğünde çarpı zaten seçilmez, düz renk çizilir.
    if (cell >= stitchCell) cell = math.min(cell.floorToDouble(), maxCell);
    final w = (cols * cell).round(), h = (rows * cell).round();
    final top = (height - h - strip) ~/ 2;
    return FilmLayout._(cols, width, height, cell, (width - w) ~/ 2, top, (left: 0, top: top + h, right: width, bottom: top + h + strip));
  }

  /// Çarpıların seçildiği en küçük hücre ve çok küçük desende hücrenin üst sınırı (piksel).
  static const double stitchCell = 4, maxCell = 48;

  final int cols;
  final int width;
  final int height;

  /// Hücre başına piksel; [stitchCell] ve üstünde tam sayıdır.
  final double cell;
  final int _left;
  final int _top;

  /// Yazı şeridi; yazı yoksa yüksekliği sıfırdır.
  final PixelRect caption;

  bool get stitches => cell >= stitchCell;
  (double, double) get origin => (_left.toDouble(), _top.toDouble());

  /// Hücrenin pikselleri. Komşu hücreler arasında boşluk ya da örtüşme olmaz.
  PixelRect rectOf(int index) {
    final x = index % cols, y = index ~/ cols;
    return (left: _left + (x * cell).round(), top: _top + (y * cell).round(), right: _left + ((x + 1) * cell).round(), bottom: _top + ((y + 1) * cell).round());
  }
}

/// Videonun o anki karesi (RGBA). Boş kumaştan başlar; işlenen her hücre bitmiş görselden kopyalanır. Kareler böylece
/// yeniden çizilmez, yalnız değişen hücreler işlenir ve video her hızda ileri geri sarılabilir.
class FilmCanvas {
  /// [empty] boş kumaş, [full] bütün ilmekleri işlenmiş desendir; [empty] bu nesneye geçer.
  FilmCanvas({required this.layout, required this.film, required Uint8List empty, required Uint8List full})
    : _empty = Uint32List.sublistView(empty),
      _full = Uint32List.sublistView(full),
      _frame = Uint32List(layout.width * layout.height) {
    for (final i in film.before) {
      _copy(_full, _empty, layout.rectOf(i));
    }
    _frame.setAll(0, _empty);
  }

  final FilmLayout layout;
  final ProgressFilm film;
  final Uint32List _empty;
  final Uint32List _full;
  final Uint32List _frame;
  int _shown = 0;

  Uint8List get rgba => Uint8List.sublistView(_frame);

  /// Sırası bilinen ilmeklerin ilk [count] tanesini gösterir, sonrakileri gizler. Değişen yerler [changed] ile bildirilir.
  void show(int count, {void Function(PixelRect r)? changed}) {
    final from = count > _shown ? _full : _empty;
    for (var k = math.min(count, _shown); k < math.max(count, _shown); k++) {
      final r = layout.rectOf(film.cells[k]);
      _copy(from, _frame, r);
      changed?.call(r);
    }
    _shown = count;
  }

  /// [rgba] görselini [at] dikdörtgenine koyar (yazı şeridi).
  void paste(Uint8List rgba, PixelRect at) {
    final src = Uint32List.sublistView(rgba), w = at.right - at.left;
    for (var y = at.top; y < at.bottom; y++) {
      final to = y * layout.width + at.left;
      _frame.setRange(to, to + w, src, (y - at.top) * w);
    }
  }

  void _copy(Uint32List from, Uint32List to, PixelRect r) {
    for (var y = r.top; y < r.bottom; y++) {
      final row = y * layout.width;
      to.setRange(row + r.left, row + r.right, from, row + r.left);
    }
  }
}

/// Kodlayıcının istediği I420 karesi (BT.709, sınırlı aralık). Yalnız değişen yerler yeniden hesaplanır.
class I420Frame {
  I420Frame(this.width, this.height) : bytes = Uint8List(width * height * 3 ~/ 2) {
    if (width.isOdd || height.isOdd) throw ArgumentError('Kare boyutu çift olmalı: ${width}x$height');
  }

  final int width;
  final int height;

  /// Önce parlaklık, sonra yarı çözünürlükte iki renk düzlemi.
  final Uint8List bytes;

  void update(Uint8List rgba, PixelRect r) {
    // Renk düzleminde bir değer 2 × 2 pikseli temsil eder; dikdörtgen dışa doğru çifte tamamlanır.
    final x0 = r.left & ~1, y0 = r.top & ~1, x1 = (r.right + 1) & ~1, y1 = (r.bottom + 1) & ~1;
    final u0 = width * height, v0 = u0 + u0 ~/ 4, half = width ~/ 2;
    for (var y = y0; y < y1; y += 2) {
      for (var x = x0; x < x1; x += 2) {
        var sr = 0, sg = 0, sb = 0;
        for (var k = 0; k < 4; k++) {
          final at = (y + (k >> 1)) * width + x + (k & 1);
          final red = rgba[at * 4], green = rgba[at * 4 + 1], blue = rgba[at * 4 + 2];
          bytes[at] = 16 + ((11966 * red + 40254 * green + 4064 * blue + 32768) >> 16);
          sr += red;
          sg += green;
          sb += blue;
        }
        final c = (y >> 1) * half + (x >> 1);
        const base = (128 << 18) + (1 << 17); // ara sonuç eksi olmaz: web'de eksi sayıda >> farklı davranır
        bytes[u0 + c] = (base - 6596 * sr - 22189 * sg + 28785 * sb) >> 18;
        bytes[v0 + c] = (base + 28785 * sr - 26145 * sg - 2640 * sb) >> 18;
      }
    }
  }
}
