import 'dart:math' as math;

import '../domain/grid.dart' show kEmptyCell;
import 'art.dart';
import 'design.dart';

const _red = 0xB5282E, _navy = 0x26406E, _cream = 0xF4E8CF, _ochre = 0xDDA23A, _green = 0x4C7F4B, _blue = 0x3B78B8, _turquoise = 0x3FA6A0;

/// Halk işlerinde yaygın öğelerden (yıldız, eli belinde, koçboynuzu, hayat ağacı, karanfil, lale, kuşlar, kenar suyu)
/// esinlenen, Kanavella için yeniden çizilmiş geometrik motifler. Belli bir eserden kopya değildir.
final folkDesigns = <Design>[
  Design('folkStar', const [_red, _navy, _cream, _ochre, _green], () {
    const red = 0, navy = 1, cream = 2, ochre = 3, green = 4;
    final a = Art(57, 57);
    for (var y = 0; y < 57; y++) {
      for (var x = 0; x < 57; x++) {
        final dx = (x - 28).abs(), dy = (y - 28).abs();
        final u = math.min(dx, dy), v = math.max(dx, dy);
        int? c;
        if (u >= 1 && u <= 8 && v > u && v <= u + 8) c = v - u == 4 && u > 1 && u < 8 ? cream : (dx < dy ? red : navy);
        if (u + (v - 14).abs() <= 3) c = u + (v - 14).abs() <= 1 ? cream : ochre;
        if ((dx - 15).abs() + (dy - 15).abs() <= 3) c = (dx - 15).abs() + (dy - 15).abs() <= 1 ? ochre : green;
        if (v == 20 || v == 28) c = navy;
        if (v >= 22 && v <= 26) c = ((u + 4) % 8 - 4).abs() <= v - 22 ? red : ochre;
        if (u >= 22) c = u == v || u + v == 48 ? cream : navy;
        if (v == 28) c = navy;
        if (c != null) a.set(x, y, c);
      }
    }
    return a;
  }),
  Design('folkFigure', const [_red, _navy, _cream, _ochre, _green], () {
    const red = 0, navy = 1, cream = 2, ochre = 3, green = 4;
    final a = Art(45, 52);
    const m = 22.5;
    a.fill(red, twin(any([box(11, 8, 14, 14), box(6, 6, 14, 9), box(6, 6, 9, 11)]), m), line: navy);
    a.fill(
      red,
      any([
        box(5, 14, 40, 18),
        twin(any([box(5, 14, 9, 28), box(5, 24, 17, 28)]), m),
      ]),
      line: navy,
    );
    a.fill(red, any([box(20, 11, 25, 30)]), line: navy);
    a.fill(red, any([box(8, 15, 37, 17), box(21, 13, 24, 29)]));
    a.fill(ochre, diamond(m, 6.5, 5), line: navy);
    a.fill(cream, diamond(m, 6.5, 2));
    a.fill(green, any([for (var i = 0; i < 9; i++) box(17.0 - i * 2, 28.0 + i * 2, 28.0 + i * 2, 30.0 + i * 2)]), line: navy);
    a.fill(red, any([for (var i = 0; i < 7; i++) box(20.0 - i * 2, 32.0 + i * 2, 25.0 + i * 2, 34.0 + i * 2)]), on: {green});
    a.fill(cream, diamond(m, 39.5, 6), on: {red});
    a.fill(navy, diamond(m, 39.5, 4), on: {cream});
    a.fill(ochre, diamond(m, 39.5, 2), on: {navy});
    a.fill(ochre, twin(any([diamond(11.5, 43.5, 1.2), diamond(16.5, 34.5, 0.6)]), m), on: {red});
    a.fill(navy, box(1, 46, 44, 51));
    for (var x = 2; x < 43; x++) {
      for (var y = 47; y < 50; y++) {
        a.set(x, y, (x - 22).abs() % 4 + (y - 48).abs() <= 1 || (x - 22).abs() % 4 - (y - 48).abs() == 3 ? ochre : cream);
      }
    }
    for (final x in [12, 18, 26, 32]) {
      a.sprite(x - 1, 15, ['.c.'], {'c': cream});
    }
    a.fill(ochre, any([diamond(m, 20.5, 1.2), diamond(m, 25.5, 1.2)]));
    return a;
  }),
  Design('folkHorn', const [_red, _navy, _cream, _ochre, _green], () {
    const red = 0, navy = 1, cream = 2, ochre = 3, green = 4;
    final a = Art(55, 55);
    Shape quad(List<Shape> s) =>
        (x, y) => s.any((f) => f((x - 27.5).abs(), (y - 27.5).abs()));
    a.fill(red, quad([box(0, 0, 1.5, 21), box(0, 18, 17, 21), box(14, 5, 17, 21), box(6, 5, 17, 8), box(6, 5, 9, 14), box(6, 11, 12, 14)]), line: navy);
    a.fill(cream, quad([box(0, 9, 0.5, 20), box(2, 19, 16, 20), box(15, 6, 16, 19)]), on: {red});
    a.fill(ochre, diamond(27.5, 27.5, 6), line: navy);
    a.fill(red, diamond(27.5, 27.5, 3));
    a.fill(cream, diamond(27.5, 27.5, 1));
    a.fill(green, quad([(x, y) => (x - 20.5).abs() + y <= 3.6]), line: navy);
    a.fill(ochre, quad([(x, y) => (x - 20.5).abs() + y <= 1]));
    for (var y = 0; y < 55; y++) {
      for (var x = 0; x < 55; x++) {
        final u = math.min((x - 27).abs(), (y - 27).abs()), v = math.max((x - 27).abs(), (y - 27).abs());
        if (v == 27) a.set(x, y, navy);
        if (v == 25) a.set(x, y, u % 4 < 2 ? red : ochre);
        if (v == 26) a.set(x, y, u % 4 == 0 || u % 4 == 1 ? red : ochre);
      }
    }
    return a;
  }),
  Design('folkTree', const [0x5B3A26, _green, 0x2F5B3A, _red, _ochre, _blue, _cream, _navy], () {
    const bark = 0, green = 1, deep = 2, red = 3, ochre = 4, blue = 5, cream = 6, navy = 7;
    final a = Art(55, 58);
    const m = 27.5;
    a.fill(bark, box(m - 1.5, 12, m + 1.5, 48));
    for (final (y, reach) in [(43.0, 15.0), (34.0, 18.0), (25.0, 15.0), (17.0, 10.0)]) {
      a.fill(bark, twin(path([(m, y), (m - reach * 0.55, y - 1.4), (m - reach, y - 6)], 1.3), m));
      for (var k = 1; k < 4; k++) {
        final t = k / 4, x = m - reach * t, yy = y - 6 * t * t;
        a.fill(k.isEven ? green : deep, twin(any([leaf(x, yy, -110, 5, 3), leaf(x, yy + 0.6, 130, 5, 3)]), m));
      }
      a.fill(red, twin(petals(m - reach, y - 7.5, 4, 1.9, 1.7, 1.5), m));
      a.fill(ochre, twin(box(m - reach - 0.6, y - 8.1, m - reach + 0.6, y - 6.9), m));
    }
    a.fill(red, any([diamond(m, 8, 5), twin(diamond(m - 5, 10, 2.4), m)]), line: navy);
    a.fill(ochre, diamond(m, 8, 2.4));
    a.fill(
      blue,
      any([
        poly([(18, 47), (37, 47), (33, 56), (22, 56)]),
        box(20, 55, 35, 58),
      ]),
      line: navy,
    );
    a.fill(cream, any([box(19, 48, 36, 49.4), for (var i = -2; i <= 2; i++) diamond(m + i * 3, 52.5, 1)]), on: {blue});
    // Dibinde yüz yüze iki kuş.
    a.fill(ochre, twin(blob([(2, 53), (7, 48.6), (12, 47), (15.6, 50), (13, 55), (7, 56)]), m), line: navy);
    a.fill(ochre, twin(oval(14.4, 47, 2.6, 2.4), m), line: navy);
    a.fill(ochre, twin(box(12, 48, 15.4, 50), m));
    a.fill(red, twin(blob([(5, 53), (8, 50.4), (11.6, 51), (9, 53.6)]), m));
    a.fill(red, twin(poly([(17, 46.2), (19, 47.5), (17, 48.6)]), m));
    a.fill(navy, twin(any([box(14, 46, 15, 47), box(8, 56, 9, 58), box(11, 56, 12, 58)]), m));
    return a;
  }),
  Design('folkCarnation', const [_red, 0x8A1C24, _cream, _navy, _turquoise, _green, 0x2F5B3A], () {
    const red = 0, wine = 1, cream = 2, navy = 3, turquoise = 4, green = 5, deep = 6;
    final a = Art(57, 60);
    const m = 28.5, by = 27.0;
    a.fill(green, path([(m, 27), (m, 59)], 2), line: deep);
    // Yelpaze: yedi dilim, uçları testere dişli.
    Shape fan(double r0, double r1, double teeth) => (x, y) {
      final deg = math.atan2(x - m, by - y) * 180 / math.pi, r = math.sqrt((x - m) * (x - m) + (y - by) * (y - by));
      if (deg.abs() > 98) return false;
      final saw = ((deg + 98) % 14 / 14 - 0.5).abs() * 2; // dişin ucunda 0
      return r >= r0 && r <= r1 - teeth * saw;
    };
    a.fill(red, fan(0, 26, 4.4), line: wine);
    a.fill(wine, (x, y) {
      final deg = (math.atan2(x - m, by - y) * 180 / math.pi + 98) % 28, r = math.sqrt((x - m) * (x - m) + (y - by) * (y - by));
      return math.min(deg, 28 - deg) * math.pi / 180 * r < 0.62 && r > 9 && r < 23;
    }, on: {red});
    a.fill(cream, (x, y) {
      final deg = (math.atan2(x - m, by - y) * 180 / math.pi + 98 + 14) % 28, r = math.sqrt((x - m) * (x - m) + (y - by) * (y - by));
      return math.min(deg, 28 - deg) * math.pi / 180 * r < 1.1 && (r - 17).abs() < 2.4;
    }, on: {red});
    a.fill(cream, fan(7.4, 9, 0), on: {red, wine});
    a.fill(turquoise, blob([(m, 22), (m + 6, 23), (m + 6, 29), (m + 3, 35), (m, 37), (m - 3, 35), (m - 6, 29), (m - 6, 23)]), line: navy);
    a.fill(
      navy,
      any([
        box(m - 0.5, 23, m + 0.5, 35),
        twin(path([(m - 1, 34), (m - 3.4, 30), (m - 4, 26)], 1), m),
      ]),
      on: {turquoise},
    );
    a.fill(green, twin(blob([(m - 1, 56), (18, 52), (9, 44), (5, 34), (3, 42), (6, 50), (15, 57)]), m), line: deep);
    a.fill(cream, twin(path([(6, 40), (10, 48), (19, 54)], 1), m), on: {green});
    a.fill(red, twin(blob([(14, 33), (18, 37), (17.4, 42), (14, 43.6), (10.6, 42), (10, 37)]), m), line: wine);
    a.fill(cream, twin(diamond(14, 39.5, 1.4), m), on: {red});
    a.fill(deep, twin(path([(14, 44.4), (17, 49), (22, 53)], 1), m), on: {green, kEmptyCell});
    return a;
  }),
  Design('folkTulip', const [_red, _navy, _cream, _turquoise, _blue, _green, 0x2F5B3A], () {
    const red = 0, navy = 1, cream = 2, turquoise = 3, blue = 4, green = 5, deep = 6;
    final a = Art(53, 60);
    const m = 26.5;
    a.fill(green, box(m - 1.5, 30, m + 1.5, 60), line: deep);
    a.fill(green, twin(blob([(m - 1, 59), (16, 53), (8, 42), (4, 26), (2, 38), (4, 49), (12, 58)]), m), line: deep);
    a.fill(turquoise, twin(path([(4.6, 34), (8, 46), (16, 56)], 1.2), m), on: {green});
    a.fill(red, twin(blob([(m, 34), (17, 30), (13.6, 20), (15, 10), (11.6, 1.6), (20, 9), (23, 20), (m, 28)]), m), line: navy);
    a.fill(red, blob([(m, 1), (30.6, 11), (32.4, 22), (30, 31), (m, 35), (23, 31), (20.6, 22), (22.4, 11)]), line: navy);
    a.fill(blue, blob([(m, 14), (28.6, 21), (m, 30), (24.4, 21)]), on: {red});
    for (final (x, y) in [(26.5, 9.5), (17.5, 17.5), (18.5, 25.5), (24.5, 32.0), (28.5, 32.0)]) {
      a.fill(cream, twin(oval(x, y, 1.1, 1.1), m), on: {red});
    }
    a.fill(cream, diamond(m, 21.5, 1.2), on: {blue});
    // Yanlarda sümbül dalları.
    a.fill(deep, twin(path([(m - 1, 52), (17, 47), (12.5, 38)], 1.1), m), on: {kEmptyCell});
    for (final (x, y) in [(12.5, 34.0), (10.5, 37.5), (14.5, 37.5), (12.5, 41.0), (16.5, 42.0)]) {
      a.fill(blue, twin(diamond(x, y, 1.6), m));
      a.fill(cream, twin(diamond(x, y, 0.4), m));
    }
    return a;
  }),
  Design('folkBirds', const [_navy, _red, _ochre, _blue, _cream, _green], () {
    const navy = 0, red = 1, ochre = 2, blue = 3, cream = 4, green = 5;
    final a = Art(59, 50);
    const m = 29.5;
    a.fill(
      green,
      any([
        box(29, 12, 30, 41),
        twin(path([(m, 36), (24, 33), (23.4, 28)], 1.2), m),
        twin(path([(m, 27), (25, 24), (24.6, 20)], 1.2), m),
      ]),
    );
    a.fill(red, blob([(6, 30), (3, 24), (1.4, 16), (7, 19), (9.4, 13), (12, 20), (15, 26), (12, 31)]), line: navy);
    a.fill(
      ochre,
      any([
        path([(4, 20), (9, 28)], 1.2),
        path([(9, 17), (11.6, 26)], 1.2),
      ]),
      on: {red},
    );
    a.fill(blue, blob([(17.6, 12), (21, 15.4), (21.6, 22), (20.4, 30), (15, 35.6), (8, 34), (6.4, 29), (12, 25), (14.6, 20), (14.6, 15)]), line: navy);
    a.fill(red, blob([(9, 30), (13, 25.6), (18, 25), (17, 30), (13, 32.6)]), line: navy);
    a.fill(
      cream,
      any([
        path([(11.6, 30), (15.6, 27)], 1),
        oval(18.4, 21, 1, 1),
        oval(16.8, 23, 0.8, 0.8),
      ]),
      on: {red, blue},
    );
    a.fill(ochre, poly([(21, 15), (25, 17), (21, 18.6)]), line: navy);
    a.fill(cream, box(17, 15, 19, 17));
    a.dots(navy, [(18, 15)]);
    a.fill(red, any([oval(15, 9.6, 1, 1.4), oval(17.5, 8.6, 1, 1.6), oval(20, 9.6, 1, 1.4)]));
    a.fill(navy, any([box(12, 36, 13, 41), box(16, 36, 17, 41)]));
    a.mirror();
    a.fill(red, heart(m, 7.4, 14), line: navy);
    a.fill(cream, pixels(27, 5, heart5));
    a.fill(red, twin(any([diamond(23.5, 26.5, 2), diamond(24.5, 18.5, 2)]), m));
    a.fill(ochre, twin(any([diamond(23.5, 26.5, 0.6), diamond(24.5, 18.5, 0.6)]), m));
    for (var x = 0; x < 59; x++) {
      final d = (x - 29).abs() % 6;
      a.set(x, 41, navy);
      a.set(x, 49, navy);
      for (var y = 43; y < 48; y++) {
        final k = math.min(d, 6 - d) + (y - 45).abs();
        if (k <= 2) a.set(x, y, k == 0 ? ochre : red);
        if (k >= 4) a.set(x, y, green);
      }
    }
    return a;
  }),
  Design('folkBorder', const [_navy, _red, _ochre, _green, _blue], () {
    const navy = 0, red = 1, ochre = 2, green = 3, blue = 4;
    final a = Art(59, 45);
    const hook = ['########..', '#......#..', '#..###.#..', '#..#...#..', '#..#####..', '#.........', '##########'];
    for (var x = 0; x < 59; x++) {
      final edge = x == 0 || x == 58;
      for (var y = 0; y < 7; y++) {
        if (hook[y][x % 10] == '#' || (edge && y == 6)) {
          a.set(x, y, navy);
          a.set(58 - x, 44 - y, navy);
        }
      }
      final d = ((x - 29).abs() + 7) % 14 - 7;
      for (var y = 0; y < 15; y++) {
        final k = d.abs() + (y - 7).abs(), o = (7 - d.abs()) + math.min(y, 14 - y);
        if (k <= 6) a.set(x, 8 + y, k == 6 || k == 5 ? red : (k == 3 || k == 4 ? ochre : (k <= 1 ? red : navy)));
        if (o <= 2) a.set(x, 8 + y, o == 0 ? ochre : green);
      }
      a.set(x, 24, green);
      a.set(x, 36, green);
    }
    for (var i = 0; i < 6; i++) {
      a.sprite(
        1 + i * 10,
        26,
        ['#..#..#', '##.#.##', '#######', '.#####.', '..###..', 'g..g..g', 'gg.g.gg', '.ggggg.', '...g...', '...g...'],
        {'#': i.isEven ? red : blue, 'g': green},
      );
      if (i < 5) a.sprite(8 + i * 10, 29, ['.o.', 'ooo', '.o.'], {'o': ochre});
    }
    return a;
  }),
];
