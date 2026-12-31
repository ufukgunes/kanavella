import 'dart:math' as math;

import 'art.dart';
import 'design.dart';

const _white = 0xFFFFFF, _leaf = 0x74A857, _deep = 0x41743A, _yellow = 0xF7CF4A, _amber = 0xD9962A;

/// Çiçekler.
final flowerDesigns = <Design>[
  Design('flowerDaisy', const [0x9FB0BF, _white, 0xDCE5EC, _yellow, _amber, _leaf, _deep, 0xD23C3C, 0x3B2A2B], () {
    const line = 0, white = 1, shade = 2, yellow = 3, amber = 4, green = 5, deep = 6, red = 7, ink = 8;
    final a = Art(46, 58);
    a.fill(green, path([(22.5, 24), (23.6, 38), (22, 57)], 2.4), line: deep);
    a.fill(green, leaf(22.6, 50, -152, 19, 9), line: deep);
    a.fill(green, leaf(23.4, 46, -24, 19, 9), line: deep);
    a.fill(deep, any([line_(21.6, 49.6, 9, 43), line_(24.4, 45.6, 38, 39.6)]), on: {green});
    a.fill(shade, petals(22.5, 18.5, 12, 11, 6.4, 2.8, -75), line: line);
    a.fill(white, petals(22.5, 18.5, 12, 11, 6.4, 2.8), line: line);
    a.fill(shade, petals(22.5, 18.5, 12, 8, 3, 0.7), on: {white});
    a.fill(yellow, oval(22.5, 18.5, 5.6, 5.2), line: amber);
    a.fill(amber, any([both(oval(22.5, 18.5, 5.6, 5.2), cut(box(0, 0, 46, 58), oval(21.4, 17.4, 5.6, 5.2)))]), on: {yellow});
    a.fill(red, oval(32, 41, 3.2, 2.6), line: ink);
    a.fill(ink, any([box(34, 39.6, 36, 42.4), box(28, 40.6, 34, 41.4)]), on: {red});
    a.dots(ink, [(30, 39), (32, 39), (30, 42), (32, 42)]);
    return a;
  }),
  Design('flowerTulips', const [0x8E2B3A, 0xD94A55, 0xF08A88, 0xB9761C, _yellow, 0xFBE79A, 0x8A3F74, 0xCB78B4, 0xEAB4DA, _leaf, _deep], () {
    const wine = 0, red = 1, salmon = 2, amber = 3, yellow = 4, pale = 5, plum = 6, mauve = 7, lilac = 8, green = 9, deep = 10;
    final a = Art(52, 58);
    a.fill(
      green,
      any([
        path([(13, 22), (17, 38), (24, 57)], 2.2),
        path([(39, 22), (35, 38), (28, 57)], 2.2),
        path([(26, 18), (26, 57)], 2.2),
      ]),
      line: deep,
    );
    a.fill(
      green,
      any([
        blob([(24, 57), (16, 50), (9, 38), (5, 27), (12, 35), (20, 45)]),
        blob([(28, 57), (36, 50), (43, 38), (47, 27), (40, 35), (32, 45)]),
      ]),
      line: deep,
    );
    a.fill(
      deep,
      any([
        path([(8, 33), (15, 44), (23, 54)], 1),
        path([(44, 33), (37, 44), (29, 54)], 1),
      ]),
      on: {green},
    );
    void tulip(double x, double y, int line, int main, int light) {
      a.fill(
        main,
        any([
          blob([(x - 7, y - 9), (x - 3, y - 6), (x, y - 1), (x, y + 8), (x - 5, y + 6), (x - 8, y)]),
          blob([(x + 7, y - 9), (x + 3, y - 6), (x, y - 1), (x, y + 8), (x + 5, y + 6), (x + 8, y)]),
        ]),
        line: line,
      );
      a.fill(main, blob([(x, y - 11), (x + 4, y - 4), (x + 4, y + 4), (x, y + 8), (x - 4, y + 4), (x - 4, y - 4)]), line: line);
      a.fill(
        light,
        any([
          path([(x - 1.4, y - 6), (x - 2, y), (x - 1, y + 5)], 1.6),
          path([(x - 6.4, y - 4), (x - 6, y + 2)], 1.4),
        ]),
        on: {main},
      );
    }

    tulip(12.5, 17.5, plum, mauve, lilac);
    tulip(39.5, 17.5, amber, yellow, pale);
    tulip(26, 12.5, wine, red, salmon);
    return a;
  }),
  Design('flowerRose', const [0x7E1F35, 0xC63A52, 0xE56C7C, 0xF6AEB4, _leaf, _deep, 0xA8CF86], () {
    const wine = 0, red = 1, pink = 2, pale = 3, green = 4, deep = 5, lime = 6;
    final a = Art(48, 58);
    a.fill(green, path([(24, 28), (24.6, 42), (22.6, 57)], 2.4), line: deep);
    for (final (x, y, d) in [(24.0, 44.0, -160.0), (24.4, 40.0, -20.0), (23.4, 52.0, 10.0)]) {
      a.fill(green, leaf(x, y, d, d == 10 ? 13 : 18, d == 10 ? 7 : 10), line: deep);
      final r = d * math.pi / 180, n = d == 10 ? 10 : 14;
      a.fill(lime, line_(x + 2 * math.cos(r), y + 2 * math.sin(r), x + n * math.cos(r), y + n * math.sin(r)), on: {green});
    }
    a.fill(green, any([leaf(24, 29, 150, 9, 4), leaf(24, 29, 30, 9, 4)]), line: deep);
    a.fill(red, blob([(24, 3), (34, 5), (40.6, 13), (39, 23), (32, 30), (24, 31.6), (16, 30), (9, 23), (7.4, 13), (14, 5)]), line: wine);
    a.fill(pink, blob([(8.4, 14), (15, 15), (22, 22), (24, 31), (16, 29.4), (9.6, 23)]), line: wine);
    a.fill(pink, blob([(39.6, 14), (33, 15), (26, 22), (24, 31), (32, 29.4), (38.4, 23)]), line: wine);
    a.fill(red, oval(24, 14, 10.6, 9.4), line: wine);
    a.fill(pink, blob([(14, 11), (20, 14), (28, 14), (34, 11), (33, 19), (24, 24), (15, 19)]), line: wine);
    a.fill(red, oval(24, 10, 6.6, 5), line: wine);
    a.fill(
      wine,
      any([
        path([(20, 11), (22, 7.6), (26, 7.6), (27.6, 10.4), (25, 12), (23, 10.4)], 1.1),
      ]),
    );
    a.fill(
      pale,
      any([
        path([(16, 14.6), (21, 17.4), (27, 17.4), (32, 14.6)], 1.2),
        path([(11, 17), (16, 18.6), (20, 23)], 1.2),
        path([(37, 17), (32, 18.6), (28, 23)], 1.2),
      ]),
      on: {pink},
    );
    return a;
  }),
  Design('flowerSunflower', const [0x8A5A16, 0xFFD23F, 0xF0A52A, 0x6B4226, 0x4A2C1A, 0xA9713F, _leaf, _deep], () {
    const line = 0, yellow = 1, orange = 2, brown = 3, dark = 4, light = 5, green = 6, deep = 7;
    final a = Art(50, 60);
    a.fill(green, path([(25, 30), (25.6, 44), (24.6, 59)], 3), line: deep);
    a.fill(green, blob([(24, 50), (16, 46), (8, 38), (4, 40), (6, 48), (14, 53)]), line: deep);
    a.fill(green, blob([(27, 46), (34, 42), (43, 35), (46.6, 38), (43, 46), (35, 49.6)]), line: deep);
    a.fill(
      deep,
      any([
        path([(7, 42), (14, 48), (23, 50.6)], 1),
        path([(44, 39), (36, 45), (28, 47)], 1),
      ]),
      on: {green},
    );
    a.fill(
      orange,
      any([
        for (var i = 0; i < 14; i++)
          leaf(25 + 8 * math.cos((i + 0.5) * math.pi / 7), 20.5 + 8 * math.sin((i + 0.5) * math.pi / 7), (i + 0.5) * 180 / 7, 11.4, 6),
      ]),
      line: line,
    );
    a.fill(
      yellow,
      any([for (var i = 0; i < 14; i++) leaf(25 + 7 * math.cos(i * math.pi / 7), 20.5 + 7 * math.sin(i * math.pi / 7), i * 180 / 7, 12.6, 6.4)]),
      line: line,
    );
    a.fill(brown, oval(25, 20.5, 9, 9), line: dark);
    a.fill(dark, oval(25, 20.5, 5, 5));
    for (var y = 11; y < 31; y++) {
      for (var x = 15; x < 36; x++) {
        if ((x + y) % 3 == 0 && (x - y) % 3 == 0 && a.at(x, y) == brown) a.set(x, y, light);
        if ((x + y).isEven && x.isOdd && a.at(x, y) == dark) a.set(x, y, brown);
      }
    }
    return a;
  }),
  Design('flowerLavender', const [0x5F4B9B, 0x8E79CF, 0xBCADE8, _leaf, _deep, 0xE7A6B4, 0xB8627A], () {
    const deep = 0, violet = 1, light = 2, green = 3, dark = 4, ribbon = 5, wine = 6;
    final a = Art(46, 58);
    const tips = [(5.0, 10.0), (13.5, 5.0), (22.5, 2.0), (31.5, 5.0), (40.0, 10.0)];
    for (final (x, y) in tips) {
      final base = 22.5 + (x - 22.5) * 0.12;
      a.fill(green, path([(x, y + 10), (22.5 + (x - 22.5) * 0.62, 30), (base, 42)], 1.2));
      a.fill(dark, path([(base, 44), (22.5 - (x - 22.5) * 0.34, 57)], 1.2));
    }
    a.fill(green, twin(any([leaf(20, 40, -118, 15, 3.4), leaf(20, 40, -135, 16, 3.4)]), 22.5));
    for (final (x, y) in tips) {
      final lean = (22.5 - x) * 0.022;
      for (var r = 0; r < 7; r++) {
        final cx = x + lean * r * 3, cy = y + r * 3.0, w = r == 0 ? 1.2 : (r < 5 ? 2.6 : 2.0);
        a.fill(r.isEven ? violet : deep, twin(oval(cx - w * 0.62, cy, w * 0.72, 1.5, 25), cx));
        a.fill(light, oval(cx, cy - 0.4, 0.8, 0.8));
      }
    }
    a.fill(ribbon, twin(blob([(22.5, 43), (16, 38.6), (12.4, 41), (13, 45.6), (17, 46.6)]), 22.5), line: wine);
    a.fill(ribbon, twin(path([(21.6, 44), (18, 49), (17, 54)], 2), 22.5), line: wine);
    a.fill(ribbon, box(20, 41, 25, 45.6, 1), line: wine);
    return a;
  }),
  Design('flowerPoppy', const [0x8E1E22, 0xD9342E, 0xF0695A, 0x2E2430, 0x6F8F4E, _leaf, _deep, _yellow], () {
    const wine = 0, red = 1, light = 2, ink = 3, olive = 4, green = 5, deep = 6, yellow = 7;
    final a = Art(54, 58);
    a.fill(
      green,
      any([
        path([(20, 22), (24, 40), (26, 57)], 1.8),
        path([(42, 30), (36, 42), (30, 57)], 1.6),
        path([(38, 13), (40, 8), (45, 8.6), (45.6, 13)], 1.4),
        path([(38, 13), (34, 34), (28, 57)], 1.4),
      ]),
      line: deep,
    );
    a.fill(
      green,
      any([
        for (final (x, y, d) in const [
          (25.0, 50.0, 205.0),
          (24.0, 44.0, 220.0),
          (26.0, 55.0, 190.0),
          (31.0, 52.0, -25.0),
          (33.0, 47.0, -40.0),
          (29.0, 56.0, -8.0),
        ])
          leaf(x, y, d, 14, 4),
      ]),
      line: deep,
    );
    a.fill(olive, oval(45.6, 16.6, 3.2, 4.4), line: deep);
    a.fill(red, box(45, 18, 46.4, 21));
    void poppy(double x, double y, double s) {
      a.fill(red, any([oval(x, y - 6 * s, 9 * s, 6.6 * s), oval(x - 7 * s, y, 8 * s, 7 * s), oval(x + 7 * s, y, 8 * s, 7 * s)]), line: wine);
      a.fill(light, any([oval(x - 3 * s, y - 9 * s, 4 * s, 1.6 * s), oval(x - 9 * s, y - 2.6 * s, 2.6 * s, 2.4 * s)]), on: {red});
      a.fill(red, oval(x, y + 4.4 * s, 9.4 * s, 6 * s), line: wine);
      a.fill(light, oval(x - 3 * s, y + 7 * s, 4 * s, 1.4 * s), on: {red});
      a.fill(ink, petals(x, y, 10, 4.2 * s, 1.5 * s, 0.9 * s));
      a.fill(olive, oval(x, y, 2.8 * s, 2.6 * s), line: ink);
      a.fill(yellow, oval(x, y, 1.1 * s, 1 * s));
    }

    poppy(41.5, 31.5, 0.62);
    poppy(18, 15.5, 1.06);
    return a;
  }),
  Design('flowerCactus', const [0x3B4A33, 0x7DB56A, 0x5A8F4E, 0xE6F0CF, 0xE56C8C, 0xF8B8C8, 0xD98254, 0xB5623A, 0xEFB48C, _yellow], () {
    const ink = 0, green = 1, deep = 2, spine = 3, rose = 4, pink = 5, clay = 6, rust = 7, light = 8, yellow = 9;
    final a = Art(42, 56);
    const m = 20.5;
    a.fill(green, path([(20, 32), (9, 31), (8, 22)], 5.6), line: ink);
    a.fill(green, path([(21, 28), (32.6, 27), (33.6, 17)], 5.6), line: ink);
    a.fill(green, box(13, 10, 28, 42, 7.4), line: ink);
    a.fill(
      green,
      any([
        path([(16, 31.8), (11, 31.4)], 5),
        path([(25, 27.6), (30, 27.2)], 5),
      ]),
    );
    a.fill(
      deep,
      any([
        box(16, 13, 17, 42),
        box(20, 11, 21, 42),
        box(24, 13, 25, 42),
        path([(8.6, 22), (9, 30)], 1),
        path([(33, 17), (32.6, 26)], 1),
      ]),
      on: {green},
    );
    for (var r = 0; r < 7; r++) {
      a.dots(spine, [(18, 15 + r * 4), (22, 15 + r * 4), (14, 17 + r * 4), (26, 17 + r * 4)]);
    }
    a.dots(spine, [(7, 24), (10, 26), (7, 28), (35, 19), (32, 21), (34, 23)]);
    a.fill(clay, poly([(8, 40), (33, 40), (30, 55), (11, 55)]), line: ink);
    a.fill(clay, box(6, 37, 35, 42, 1), line: ink);
    a.fill(light, any([box(7, 38, 34, 39), box(11, 44, 13, 52)]), on: {clay});
    a.fill(rust, any([box(27, 43, 30, 55), box(8, 41, 33, 42)]), on: {clay});
    a.fill(light, both(line([(10, 48), (14, 46), (18, 48), (22, 46), (26, 48), (30, 46)], 1.2), box(10, 44, 31, 50)), on: {clay, rust});
    a.fill(pink, petals(m, 7, 7, 3.8, 2.8, 1.9), line: rose);
    a.fill(yellow, oval(m, 7, 1.7, 1.7));
    a.fill(pink, petals(7.6, 17, 5, 2, 1.8, 1.4), line: rose);
    a.dots(yellow, [(7, 16), (7, 17)]);
    return a;
  }),
  Design('flowerWreath', const [_deep, _leaf, 0xD9607A, 0xF6B3BF, 0x6E8FD0, 0xB4C9F0, _yellow, _white], () {
    const deep = 0, green = 1, rose = 2, pink = 3, blue = 4, sky = 5, yellow = 6, white = 7;
    final a = Art(58, 58);
    const c = 29.0, r = 21.0;
    a.fill(deep, ring(c, c, r + 0.7, r + 0.7, 1.4));
    for (var i = 0; i < 32; i++) {
      final t = i * math.pi / 16, x = c + r * math.cos(t), y = c + r * math.sin(t), d = i * 11.25 + 90;
      a.fill(i.isEven ? green : deep, any([leaf(x, y, d - 48, 6, 3.4), leaf(x, y, d + 48, 6, 3.4)]));
    }
    for (var i = 0; i < 8; i++) {
      final t = (i * 45 - 90) * math.pi / 180, x = (c + r * math.cos(t)).floor() + 0.5, y = (c + r * math.sin(t)).floor() + 0.5;
      if (i.isEven) {
        a.fill(pink, petals(x, y, 5, 3, 2.5, 2.1), line: rose);
        a.fill(yellow, oval(x, y, 1.4, 1.4));
      } else {
        a.fill(sky, petals(x, y, 5, 2.2, 1.9, 1.6), line: blue);
        a.fill(white, oval(x, y, 1, 1));
      }
    }
    return a;
  }, open: true),
];

Shape line_(double x0, double y0, double x1, double y1) => line([(x0, y0), (x1, y1)], 1);
