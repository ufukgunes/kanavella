import 'dart:math' as math;
import 'dart:typed_data';

import '../domain/grid.dart';

/// Tasarım çizmek için küçük araç. Biçimler ilmek ızgarasına kenar yumuşatma olmadan basılır: hücrenin
/// ortası biçimin içindeyse hücre o renktir. Birim ilmektir; (0, 0) sol üst köşedir.
typedef Shape = bool Function(double x, double y);

typedef Pt = (double, double);

Shape oval(double cx, double cy, double rx, double ry, [double deg = 0]) {
  final a = deg * math.pi / 180, c = math.cos(a), s = math.sin(a);
  return (x, y) {
    final dx = x - cx, dy = y - cy;
    final u = (dx * c + dy * s) / rx, v = (dy * c - dx * s) / ry;
    return u * u + v * v <= 1;
  };
}

/// Dikdörtgen; [r] köşe yuvarlaklığı.
Shape box(double x0, double y0, double x1, double y1, [double r = 0]) => (x, y) {
  if (x < x0 || x > x1 || y < y0 || y > y1) return false;
  final dx = math.max(math.max(x0 + r - x, x - x1 + r), 0), dy = math.max(math.max(y0 + r - y, y - y1 + r), 0);
  return dx * dx + dy * dy <= r * r || dx == 0 || dy == 0;
};

Shape poly(List<Pt> p) => (x, y) {
  var inside = false;
  for (var i = 0, j = p.length - 1; i < p.length; j = i++) {
    final (xi, yi) = p[i];
    final (xj, yj) = p[j];
    if ((yi > y) != (yj > y) && x < (xj - xi) * (y - yi) / (yj - yi) + xi) inside = !inside;
  }
  return inside;
};

/// Noktalardan geçen yumuşak kapalı biçim.
Shape blob(List<Pt> p) => poly(_smooth(p, closed: true));

/// Noktalardan geçen yumuşak çizgi, [w] kalınlığında.
Shape path(List<Pt> p, double w) => line(_smooth(p, closed: false), w);

/// Düz parçalı çizgi.
Shape line(List<Pt> p, double w) => (x, y) {
  for (var i = 0; i + 1 < p.length; i++) {
    final (ax, ay) = p[i];
    final (bx, by) = p[i + 1];
    final dx = bx - ax, dy = by - ay, l = dx * dx + dy * dy;
    final t = l == 0 ? 0.0 : (((x - ax) * dx + (y - ay) * dy) / l).clamp(0.0, 1.0);
    final ex = x - ax - t * dx, ey = y - ay - t * dy;
    if (ex * ex + ey * ey <= w * w / 4) return true;
  }
  return false;
};

Shape ring(double cx, double cy, double rx, double ry, double w) => cut(oval(cx, cy, rx, ry), oval(cx, cy, rx - w, ry - w));

/// Merkezi (cx, cy), eni [w] olan kalp.
Shape heart(double cx, double cy, double w) => (x, y) {
  final u = (x - cx) / w * 2.4, v = (cy - y) / w * 2.4 + 0.1;
  final a = u * u + v * v - 1;
  return a * a * a - u * u * v * v * v <= 0;
};

/// [n] köşeli yıldız; [deg] ilk köşenin yönü (−90 yukarı).
Shape star(double cx, double cy, double outer, double inner, int n, [double deg = -90]) => poly([
  for (var i = 0; i < 2 * n; i++)
    (
      cx + (i.isEven ? outer : inner) * math.cos((deg + i * 180 / n) * math.pi / 180),
      cy + (i.isEven ? outer : inner) * math.sin((deg + i * 180 / n) * math.pi / 180),
    ),
]);

/// (cx, cy) noktasından [deg] yönüne uzanan yaprak: dipte ve uçta sivri.
Shape leaf(double cx, double cy, double deg, double length, double width) {
  final a = deg * math.pi / 180, c = math.cos(a), s = math.sin(a);
  return (x, y) {
    final dx = x - cx, dy = y - cy, t = (dx * c + dy * s) / length;
    return t >= 0 && t <= 1 && (dy * c - dx * s).abs() <= width / 2 * math.sin(math.pi * math.pow(t, 0.85));
  };
}

/// Merkezden dışa doğru [n] oval taç yaprak.
Shape petals(double cx, double cy, int n, double dist, double rx, double ry, [double deg = -90]) => any([
  for (var i = 0; i < n; i++)
    oval(cx + dist * math.cos((deg + i * 360 / n) * math.pi / 180), cy + dist * math.sin((deg + i * 360 / n) * math.pi / 180), rx, ry, deg + i * 360 / n),
]);

/// Elle dizilmiş küçük biçim: '#' olan hücreler. Küçük kalp ve yıldız formülle çizilince tanınmaz.
Shape pixels(int x, int y, List<String> rows) => (px, py) {
  final r = py.floor() - y, c = px.floor() - x;
  return r >= 0 && r < rows.length && c >= 0 && c < rows[r].length && rows[r][c] == '#';
};

const heart5 = ['.#.#.', '#####', '#####', '.###.', '..#..'];
const heart7 = ['.##.##.', '#######', '#######', '.#####.', '..###..', '...#...'];
const heart9 = ['.###.###.', '#########', '#########', '#########', '.#######.', '..#####..', '...###...', '....#....'];
const star7 = ['...#...', '...#...', '#######', '.#####.', '..###..', '.##.##.', '.#...#.'];
const star5 = ['..#..', '..#..', '#####', '..#..', '..#..'];

/// Dört yana ve çaprazlara basamaklı eşkenar dörtgen.
Shape diamond(double cx, double cy, double r) =>
    (x, y) => (x - cx).abs() + (y - cy).abs() <= r;

/// Biçimi (cx, cy) çevresinde [deg] derece döndürür.
Shape turn(Shape s, double cx, double cy, double deg) {
  final a = -deg * math.pi / 180, c = math.cos(a), n = math.sin(a);
  return (x, y) => s(cx + (x - cx) * c - (y - cy) * n, cy + (x - cx) * n + (y - cy) * c);
}

Shape any(List<Shape> s) =>
    (x, y) => s.any((f) => f(x, y));
Shape both(Shape a, Shape b) =>
    (x, y) => a(x, y) && b(x, y);
Shape cut(Shape a, Shape b) =>
    (x, y) => a(x, y) && !b(x, y);

/// Biçimin [axis] dikey eksenine göre aynası.
Shape flip(Shape s, double axis) =>
    (x, y) => s(2 * axis - x, y);

/// Biçim ve aynası birlikte.
Shape twin(Shape s, double axis) =>
    (x, y) => s(x, y) || s(2 * axis - x, y);

List<Pt> _smooth(List<Pt> p, {required bool closed}) {
  final n = p.length, out = <Pt>[];
  Pt at(int i) => closed ? p[(i + n) % n] : p[i.clamp(0, n - 1)];
  for (var i = 0; i < (closed ? n : n - 1); i++) {
    final (ax, ay) = at(i - 1);
    final (bx, by) = at(i);
    final (cx, cy) = at(i + 1);
    final (dx, dy) = at(i + 2);
    for (var k = 0; k < 10; k++) {
      final t = k / 10, t2 = t * t, t3 = t2 * t;
      double f(double a, double b, double c, double d) => 0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t2 + (3 * b - a - 3 * c + d) * t3);
      out.add((f(ax, bx, cx, dx), f(ay, by, cy, dy)));
    }
  }
  if (!closed) out.add(p.last);
  return out;
}

/// Üzerine çizilen ızgara. Renkler tasarımın kendi renk listesindeki sıra numaralarıdır.
class Art {
  Art(this.width, this.height) : _c = Uint16List(width * height)..fillRange(0, width * height, kEmptyCell);

  final int width;
  final int height;
  final Uint16List _c;

  int at(int x, int y) => x < 0 || y < 0 || x >= width || y >= height ? kEmptyCell : _c[y * width + x];

  void set(int x, int y, int color) {
    if (x >= 0 && y >= 0 && x < width && y < height) _c[y * width + x] = color;
  }

  /// Biçimi boyar. [line] verilirse çevresine bir ilmeklik çizgi çeker; [on] verilirse yalnız o renklerin üstüne işler.
  void fill(int color, Shape s, {int? line, Set<int>? on}) {
    final hit = <int>{
      for (var y = 0; y < height; y++)
        for (var x = 0; x < width; x++)
          if ((on == null || on.contains(at(x, y))) && s(x + 0.5, y + 0.5)) y * width + x,
    };
    if (line != null) {
      for (final i in hit) {
        final x = i % width, y = i ~/ width;
        for (final (dx, dy) in const [(1, 0), (-1, 0), (0, 1), (0, -1)]) {
          if (!hit.contains((y + dy) * width + x + dx) || x + dx < 0 || x + dx >= width) set(x + dx, y + dy, line);
        }
      }
    }
    for (final i in hit) {
      _c[i] = color;
    }
  }

  /// Elle dizilmiş ayrıntı: her harfin rengi [colors] içindedir, nokta atlanır.
  void sprite(int x, int y, List<String> rows, Map<String, int> colors, {bool flipped = false}) {
    for (var r = 0; r < rows.length; r++) {
      for (var c = 0; c < rows[r].length; c++) {
        final v = colors[rows[r][flipped ? rows[r].length - 1 - c : c]];
        if (v != null) set(x + c, y + r, v);
      }
    }
  }

  /// Işıklı yuvarlak göz çifti; soldakinin sol üst köşesi (x, y), eksen [axis]. Işık iki gözde de soldadır.
  void eyes(double axis, int x, int y, {required int ink, required int light, bool small = false}) {
    final rows = small ? const ['.ii.', 'iwii', 'iiii', '.ii.'] : const ['.ii.', 'iwii', 'iiii', 'iiii', '.ii.'];
    for (final left in [x, (2 * axis).round() - x - 4]) {
      sprite(left, y, rows, {'i': ink, 'w': light});
    }
  }

  void dots(int color, List<(int, int)> at) {
    for (final (x, y) in at) {
      set(x, y, color);
    }
  }

  /// Sol yarıyı sağa aynalar (ortadaki sütun yerinde kalır).
  void mirror() {
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width ~/ 2; x++) {
        set(width - 1 - x, y, at(x, y));
      }
    }
  }

  /// Boş kenarları atılmış desen.
  PatternGrid trimmed() {
    var x0 = width, y0 = height, x1 = -1, y1 = -1;
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        if (at(x, y) == kEmptyCell) continue;
        x0 = math.min(x0, x);
        x1 = math.max(x1, x);
        y0 = math.min(y0, y);
        y1 = math.max(y1, y);
      }
    }
    final g = PatternGrid(x1 - x0 + 1, y1 - y0 + 1);
    for (var y = 0; y < g.height; y++) {
      for (var x = 0; x < g.width; x++) {
        g.set(x, y, at(x0 + x, y0 + y));
      }
    }
    return g;
  }
}
