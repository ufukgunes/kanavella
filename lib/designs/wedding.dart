import 'dart:math' as math;

import 'art.dart';
import 'design.dart';

const _ink = 0x4A3B4A, _white = 0xFFFFFF, _pink = 0xF3B8C4, _rose = 0xD9708A, _gold = 0xE9BE57, _leaf = 0x7FA66B, _deep = 0x547A48, _cream = 0xFBF0DC;

/// Kalbin çevresinde eşit aralıklı [n] nokta; ilk nokta üstteki girintidedir.
List<Pt> _alongHeart(double cx, double cy, double scale, int n) {
  Pt at(double t) {
    final s = math.sin(t);
    return (cx + scale * 16 * s * s * s, cy - scale * (13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)));
  }

  const steps = 720;
  final lengths = <double>[0];
  for (var i = 1; i <= steps; i++) {
    final (ax, ay) = at((i - 1) * 2 * math.pi / steps);
    final (bx, by) = at(i * 2 * math.pi / steps);
    lengths.add(lengths.last + math.sqrt((bx - ax) * (bx - ax) + (by - ay) * (by - ay)));
  }
  final out = <Pt>[];
  for (var k = 0, i = 0; k < n; k++) {
    while (lengths[i] < lengths.last * k / n) {
      i++;
    }
    out.add(at(i * 2 * math.pi / steps));
  }
  return out;
}

const _roseArt = ['..ddd..', '.dlppd.', 'dlpddpd', 'dppdlpd', 'dpdllpd', '.dpppd.', '..ddd..'];

/// Düğün.
final weddingDesigns = <Design>[
  Design('weddingRings', const [0x9A6A1E, _gold, 0xF9E3A2, 0xBFE3F0, _white, _rose, _pink, _leaf], () {
    const line = 0, gold = 1, light = 2, ice = 3, white = 4, rose = 5, pink = 6, leafy = 7;
    final a = Art(56, 46);
    final left = ring(20, 27, 13, 13, 3.6), right = ring(36, 27, 13, 13, 3.6);
    a.fill(gold, left, line: line);
    a.fill(light, both(left, oval(17, 24, 13, 13)), on: {gold});
    a.fill(gold, both(left, cut(oval(20, 27, 13, 13), oval(18.6, 25.6, 12.2, 12.2))), on: {light});
    a.fill(gold, right, line: line);
    a.fill(light, both(right, cut(oval(33, 24, 13, 13), oval(37.6, 28.6, 11.6, 11.6))), on: {gold});
    // Soldaki halka alttaki kesişmede öne geçer; böylece halkalar birbirine geçmiş görünür.
    final front = box(22, 30, 34, 42);
    a.fill(line, both(ring(20, 27, 14.2, 14.2, 6), front));
    a.fill(gold, both(left, front));
    a.fill(light, both(both(left, front), oval(18, 25, 13, 13)));
    a.fill(ice, poly([(13, 5), (27, 5), (31, 9), (20, 18), (9, 9)]), line: line);
    a.fill(
      white,
      any([
        poly([(13, 5), (18, 5), (15, 9), (9.6, 9)]),
        poly([(16, 10), (20, 10), (20, 17)]),
      ]),
      on: {ice},
    );
    a.fill(line, any([box(10, 9, 30, 10)]), on: {ice, white});
    a.fill(
      light,
      any([
        for (final (x, y) in const [(33, 3), (1, 12)]) pixels(x, y, star5),
      ]),
    );
    a.fill(leafy, any([leaf(38, 41, 200, 9, 4.6), leaf(42, 41, -20, 9, 4.6)]));
    a.fill(pink, petals(40, 40, 5, 2.8, 2.3, 2), line: rose);
    a.fill(light, oval(40, 40, 1.4, 1.4));
    return a;
  }),
  Design('weddingCake', const [_ink, _white, 0xE7DDE6, _pink, _rose, _leaf, _gold], () {
    const ink = 0, white = 1, shade = 2, pink = 3, rose = 4, green = 5, gold = 6;
    final a = Art(46, 50);
    a.fill(gold, box(1, 43, 44, 45.6, 1), line: ink);
    a.fill(gold, box(17, 46, 28, 49), line: ink);
    for (final (x0, y0, x1, y1) in [(5.0, 30.0, 40.0, 42.4), (10.0, 19.0, 35.0, 30.0), (15.0, 9.0, 30.0, 19.0)]) {
      final tier = box(x0, y0, x1, y1);
      a.fill(white, tier, line: ink);
      a.fill(shade, both(tier, box(x1 - 3, y0, x1, y1)), on: {white});
      a.fill(pink, both(tier, any([box(x0, y0, x1, y0 + 2), for (var x = x0 + 2.5; x < x1; x += 5) oval(x, y0 + 2, 2, 2.4)])), on: {white, shade});
      a.fill(rose, both(tier, box(x0, y1 - 1.4, x1, y1)), on: {white, shade});
    }
    for (final (x, y) in [(9, 27), (30, 15), (17, 36)]) {
      a.fill(green, any([leaf(x + 1.0, y + 4.0, 160, 5, 3), leaf(x + 6.0, y + 4.0, 20, 5, 3)]));
      a.sprite(x, y, _roseArt, {'d': rose, 'p': pink, 'l': white});
    }
    a.fill(rose, pixels(18, 1, heart9), line: ink);
    a.dots(white, [(20, 3), (20, 4)]);
    return a;
  }),
  Design('weddingDoves', const [0x6B7C93, _white, 0xD5DEE8, _rose, _pink, _leaf, _deep, 0xE79A4B], () {
    const line = 0, white = 1, shade = 2, rose = 3, pink = 4, green = 5, deep = 6, beak = 7;
    final a = Art(59, 46);
    a.fill(deep, path([(5, 37), (16, 39.4), (29.5, 38), (43, 39.4), (54, 37)], 1.2));
    a.fill(
      green,
      twin(
        any([
          for (var i = 0; i < 5; i++) ...[leaf(7.0 + i * 5, 38, -145, 6, 2.8), leaf(9.0 + i * 5, 39.4, 145, 6, 2.8)],
        ]),
        29.5,
      ),
    );
    a.fill(white, blob([(17, 27), (10, 27), (4, 23), (1.6, 27), (5, 32), (12, 34)]), line: line);
    a.fill(white, blob([(23, 11.6), (26.4, 14), (26.6, 19), (25, 26), (20, 33), (12, 34.4), (9, 30), (12, 25), (18, 19), (19, 14)]), line: line);
    a.fill(shade, blob([(12, 30), (18, 31.6), (24, 27), (20, 33), (12, 34.4)]), on: {white});
    a.fill(white, blob([(20, 22), (16, 17), (9, 12.4), (4.6, 11), (6, 17), (8, 23), (12, 28.6), (17, 29)]), line: line);
    a.fill(
      shade,
      any([
        path([(8, 15), (13, 20), (18, 25)], 1.2),
        path([(8.4, 20), (12, 24), (15.6, 27)], 1.2),
      ]),
      on: {white},
    );
    a.fill(beak, poly([(26.4, 15), (29, 17), (26.4, 18.6)]));
    a.sprite(23, 14, ['ii', 'ii'], {'i': line});
    a.fill(pink, oval(24.6, 18.6, 1.2, 0.9), on: {white});
    a.fill(line, any([line_(19, 34, 19, 37), line_(15, 34, 15, 37)]));
    a.mirror();
    a.fill(rose, heart(29.5, 6.6, 13));
    a.fill(pink, any([box(25, 3, 27, 6)]), on: {rose});
    return a;
  }),
  Design('weddingCouple', const [_ink, 0xF6D3B8, 0x7A4B32, 0x3E4A66, _white, 0xE4E1EC, _rose, _pink, _leaf, 0xB5714A], () {
    const ink = 0, skin = 1, brown = 2, suit = 3, white = 4, shade = 5, rose = 6, pink = 7, green = 8, ginger = 9;
    final a = Art(54, 52);
    a.fill(shade, blob([(37, 2), (47, 6), (50, 18), (51, 34), (47, 42), (36, 30), (28, 40), (25.6, 30), (27, 12)]), line: ink);
    a.fill(white, blob([(33, 23), (41, 23), (43, 32), (49, 44), (50, 49.6), (37, 50.6), (24.6, 49.6), (25.6, 44), (31, 32)]), line: ink);
    a.fill(
      shade,
      any([
        path([(34, 34), (31, 42), (30, 49)], 1.2),
        path([(40, 34), (43, 42), (44, 49)], 1.2),
        path([(37, 36), (37, 49)], 1.2),
      ]),
      on: {white},
    );
    a.fill(suit, blob([(10, 24), (20, 24), (23.6, 28), (24, 38), (22, 41), (8, 41), (6, 38), (6.4, 28)]), line: ink);
    a.fill(suit, any([box(8.6, 40, 14, 49), box(16, 40, 21.4, 49)]), line: ink);
    a.fill(ink, any([box(7, 47, 14, 50, 1), box(16, 47, 23, 50, 1)]));
    a.fill(white, poly([(11, 23), (19, 23), (15, 34)]));
    a.fill(
      ink,
      any([
        line([(11, 24), (15, 34)], 1),
        line([(19, 24), (15, 34)], 1),
        box(14.6, 34, 15.4, 41),
      ]),
    );
    a.sprite(12, 24, ['r...r', 'rrrrr', 'r...r'], {'r': rose});
    for (final (x, hair) in [(15.0, brown), (37.0, ginger)]) {
      a.fill(hair, oval(x, 11, 9.4, 9), line: ink);
      a.fill(skin, oval(x, 14, 8, 7.8), line: ink);
      a.eyes(x, x.toInt() - 6, 13, ink: ink, light: white, small: true);
      a.sprite(x.toInt() - 2, 18, ['i..i', '.ii.'], {'i': ink});
      a.fill(pink, twin(oval(x - 5, 18.4, 1.5, 1), x), on: {skin});
    }
    a.fill(brown, blob([(7.4, 14), (6.6, 7), (12, 2.4), (20, 2.6), (23.8, 8), (22.6, 13), (20, 9), (13, 10), (9.6, 10)]), line: ink);
    a.fill(ginger, blob([(29, 15), (29, 7), (33, 3), (41, 3), (45, 7), (45, 15), (42, 9.4), (37, 7.6), (32, 9.4)]), line: ink);
    for (final x in [30, 34, 38, 42]) {
      a.sprite(x - 1, 2 + (x == 30 || x == 42 ? 2 : 0), ['.r.', 'rpr', '.r.'], {'r': rose, 'p': white});
    }
    a.fill(
      skin,
      any([
        path([(32, 26), (30.6, 31), (36, 34)], 2.4),
        path([(42, 26), (43.4, 31), (38, 34)], 2.4),
      ]),
      line: ink,
    );
    a.fill(green, any([leaf(37, 35, 160, 7, 4), leaf(37, 35, 20, 7, 4), leaf(37, 35, 90, 7, 4)]));
    for (final (x, y) in [(33, 32), (37, 32), (35, 35)]) {
      a.sprite(x, y, ['.r.', 'rpr', '.r.'], {'r': rose, 'p': pink});
    }
    a.sprite(20, 28, ['.r.', 'rpr', '.r.'], {'r': rose, 'p': pink});
    return a;
  }),
  Design('weddingWreath', const [_deep, _leaf, _rose, _pink, _white, _gold], () {
    const deep = 0, green = 1, rose = 2, pink = 3, white = 4, gold = 5;
    final a = Art(60, 56);
    const n = 40;
    final p = _alongHeart(29.5, 25.4, 1.52, n);
    a.fill(deep, line([...p, p.first], 1.1));
    for (var i = 0; i < n; i++) {
      final (x, y) = p[i];
      final (px, py) = p[(i + n - 1) % n];
      final (qx, qy) = p[(i + 1) % n];
      final deg = math.atan2(qy - py, qx - px) * 180 / math.pi;
      a.fill(i.isEven ? green : deep, any([leaf(x, y, deg - 55, 5.2, 3), leaf(x, y, deg + 55, 5.2, 3)]));
    }
    // Üstteki girintide gül yok: ortada bir satır yazıya yer kalır.
    for (var i = 5; i < n; i += 5) {
      final (x, y) = p[i];
      a.sprite(x.floor() - 3, y.floor() - 3, _roseArt, {'d': rose, 'p': pink, 'l': white});
    }
    for (var i = 2; i < n; i += 5) {
      final (x, y) = p[i];
      a.sprite(x.floor() - 1, y.floor() - 1, ['.w.', 'wgw', '.w.'], {'w': white, 'g': gold});
    }
    return a;
  }, open: true),
  Design('weddingToast', const [0x7D8CA3, 0xE3EEF6, _gold, 0xF7DE95, _white, _rose, _pink], () {
    const line = 0, glass = 1, wine = 2, light = 3, white = 4, rose = 5, pink = 6;
    final a = Art(55, 53);
    Shape t(Shape s) {
      final tilted = turn(s, 17, 30, 14);
      return (x, y) => tilted(x, y - 5);
    }

    final bowl = blob([(12.6, 8), (17, 7.6), (21.4, 8), (22.4, 16), (21, 24), (17, 27.4), (13, 24), (11.6, 16)]);
    a.fill(glass, t(any([box(15.8, 27, 18.2, 41), oval(17, 42, 6.4, 1.9)])), line: line);
    a.fill(glass, t(bowl), line: line);
    a.fill(wine, t(both(bowl, box(0, 13.6, 40, 30))));
    a.fill(light, t(both(bowl, any([box(0, 13.6, 40, 15.4), box(12, 15, 14.4, 24)]))), on: {wine});
    a.dots(white, [(20, 22), (18, 25), (21, 26), (17, 29), (19, 30)]);
    a.mirror();
    a.fill(rose, pixels(23, 1, heart9));
    a.dots(white, [(24, 2), (24, 3)]);
    a.fill(pink, twin(any([pixels(6, 6, heart5), pixels(2, 17, heart5)]), 27.5));
    a.fill(wine, twin(pixels(13, 2, star5), 27.5));
    a.fill(rose, pixels(25, 40, heart5));
    return a;
  }),
  Design('weddingBouquet', const [0x9A3F58, _rose, _pink, _white, _leaf, _deep, _cream, 0xD9C6A5, _gold], () {
    const wine = 0, rose = 1, pink = 2, white = 3, green = 4, deep = 5, paper = 6, fold = 7, gold = 8;
    final a = Art(50, 54);
    const m = 24.5;
    a.fill(green, twin(any([leaf(14, 20, 200, 13, 6), leaf(14, 14, 230, 12, 5.4), leaf(20, 10, 250, 10, 5), leaf(15, 26, 165, 12, 5.4)]), m), line: deep);
    a.fill(deep, any([box(20, 44, 21, 53), box(24, 44, 25, 53.6), box(28, 44, 29, 53), box(22, 44, 23, 52)]));
    a.fill(paper, poly([(9, 24), (40, 24), (29, 46), (20, 46)]), line: fold);
    a.fill(
      fold,
      any([
        line([(14, 26), (22, 45)], 1),
        line([(35, 26), (27, 45)], 1),
        line([(24.5, 30), (24.5, 45)], 1),
      ]),
      on: {paper},
    );
    for (final (x, y, r, main, light) in [
      (24.5, 9.5, 5.6, rose, pink),
      (14.5, 14.0, 5.6, pink, white),
      (34.5, 14.0, 5.6, pink, white),
      (24.5, 18.6, 6.2, pink, white),
      (12.5, 23.6, 5.2, rose, pink),
      (36.5, 23.6, 5.2, rose, pink),
      (19.0, 27.0, 5.2, rose, pink),
      (30.0, 27.0, 5.2, rose, pink),
    ]) {
      a.fill(main, oval(x, y, r, r), line: wine);
      a.fill(light, ring(x, y, r - 1.4, r - 1.4, 1.1), on: {main});
      a.fill(main, both(ring(x, y, r - 1.4, r - 1.4, 1.1), box(x, y, x + 8, y + 8)), on: {light});
      a.fill(
        main == rose ? wine : rose,
        any([
          oval(x, y, 1.4, 1.4),
          path([(x - 1, y + 2.4), (x + 2, y + 1.6), (x + 2.4, y - 1)], 1),
        ]),
      );
    }
    a.fill(gold, twin(poly([(24.5, 43), (16, 39), (16, 47)]), m), line: wine);
    a.fill(
      gold,
      any([
        twin(path([(24, 44), (20, 50)], 2), m),
        oval(m, 43, 2.2, 2.2),
      ]),
      line: wine,
    );
    return a;
  }),
  Design('weddingCar', const [_ink, 0x9CC9D8, 0x6CA3B8, 0xE8F4F8, _white, _rose, _pink, _gold, 0xA9A4B0], () {
    const ink = 0, body = 1, deep = 2, glass = 3, white = 4, rose = 5, pink = 6, gold = 7, metal = 8;
    final a = Art(60, 44);
    a.fill(body, blob([(9, 23), (13, 11), (18, 8), (30, 8), (34, 11), (39, 22), (25, 25)]), line: ink);
    a.fill(
      glass,
      any([
        poly([(13, 22), (16, 12), (23, 11), (23, 22)]),
        poly([(26, 11), (31, 11.6), (35.4, 22), (26, 22)]),
      ]),
      line: ink,
    );
    a.fill(
      white,
      any([
        line([(15.6, 20), (19, 13)], 1.2),
        line([(28, 20), (30.4, 14)], 1.2),
      ]),
      on: {glass},
    );
    a.fill(body, blob([(3, 27), (6, 22), (16, 21.6), (40, 21.6), (46, 25), (46.4, 33), (42, 35.6), (7, 35.6), (2.8, 33)]), line: ink);
    a.fill(deep, box(3, 32, 46, 36), on: {body});
    a.fill(gold, any([box(4, 28.6, 45.4, 29.6), oval(5, 26, 1.8, 2)]), on: {body});
    a.fill(ink, box(24, 22, 25, 34), on: {body, deep, gold});
    a.fill(gold, box(26.6, 25.6, 29.6, 26.8));
    a.fill(metal, any([box(0.6, 32.6, 5, 34.8, 1), box(44, 32.6, 49, 34.8, 1)]), line: ink);
    for (final x in [12.5, 36.5]) {
      a.fill(ink, oval(x, 36, 6, 6));
      a.fill(white, oval(x, 36, 3.8, 3.8));
      a.fill(metal, oval(x, 36, 2, 2));
    }
    a.sprite(41, 24, ['wwwww', 'wrrrw', 'w.r.w', 'wwwww'], {'w': white, 'r': rose, '.': white});
    a.fill(
      ink,
      any([
        path([(48, 34), (51, 37), (53, 38)], 1),
        path([(48, 34), (52, 34.6), (55, 33)], 1),
      ]),
    );
    a.fill(metal, any([box(53, 37, 57, 41), box(55, 31, 59, 35)]), line: ink);
    a.fill(rose, pixels(41, 12, heart7));
    a.fill(pink, any([pixels(50, 17, heart7), pixels(47, 5, heart5)]));
    a.fill(rose, pixels(54, 2, heart5));
    a.fill(rose, twin(poly([(12, 25.5), (8.4, 23), (8.4, 28)]), 12));
    a.fill(white, box(11, 25, 13, 26));
    return a;
  }),
];

Shape line_(double x0, double y0, double x1, double y1) => line([(x0 + 0.5, y0), (x1 + 0.5, y1)], 1);
