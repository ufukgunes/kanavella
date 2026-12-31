import 'art.dart';
import 'design.dart';

const _ink = 0x4A3B4A, _white = 0xFFFFFF, _pink = 0xF4B3C0, _rose = 0xE07F95, _sky = 0xA9D3EA, _blue = 0x6FA8CF, _cream = 0xFBEBCB, _gold = 0xF2C65A;

/// Bebek.
final babyDesigns = <Design>[
  Design('babyTeddy', const [_ink, 0xC8925A, 0xA06C3C, 0xF1D9B5, _white, _rose, _pink, _blue], () {
    const ink = 0, fur = 1, dark = 2, light = 3, white = 4, rose = 5, pink = 6, blue = 7;
    final a = Art(46, 48);
    const m = 22.5;
    a.fill(fur, twin(oval(11, 38, 5, 5.4, 20), m), line: ink);
    a.fill(fur, blob([(22.5, 22), (31, 27), (33, 35), (30, 41.5), (22.5, 43), (15, 41.5), (12, 35), (14, 27)]), line: ink);
    a.fill(light, oval(m, 35, 6.6, 6.6), on: {fur});
    a.fill(fur, twin(oval(13, 40, 5.4, 4.6), m), line: ink);
    a.fill(light, twin(oval(13, 40.4, 3.2, 2.8), m), on: {fur});
    a.fill(fur, twin(oval(11.6, 6.6, 5, 4.8), m), line: ink);
    a.fill(light, twin(oval(11.6, 6.8, 2.8, 2.6), m), on: {fur});
    a.fill(fur, oval(m, 14, 13.4, 11.4), line: ink);
    a.fill(dark, twin(path([(10, 17), (12, 21.4), (16, 24)], 1.3), m), on: {fur});
    a.fill(light, oval(m, 18, 5.6, 4.4), on: {fur});
    a.eyes(m, 14, 11, ink: ink, light: white);
    a.sprite(20, 15, ['iiiii', '.iii.', '..i..', 'i.i.i', '.i.i.'], {'i': ink});
    a.fill(pink, twin(oval(13.4, 18.6, 1.9, 1.4), m), on: {fur});
    a.fill(
      blue,
      any([
        twin(poly([(22.5, 26), (15, 22.6), (15, 29.6)]), m),
      ]),
      line: ink,
    );
    a.fill(blue, oval(m, 26, 1.9, 1.9), line: ink);
    a.fill(rose, pixels(19, 33, heart7), line: ink);
    a.fill(fur, twin(oval(15.4, 34, 3, 2.4, 30), m), line: ink);
    return a;
  }),
  Design('babyMoon', const [_ink, 0xF7D77E, 0xE3B24A, _white, _pink, _sky, _blue, 0xE6EFF6], () {
    const ink = 0, moon = 1, shade = 2, white = 3, pink = 4, sky = 5, blue = 6, mist = 7;
    final a = Art(52, 46);
    a.fill(moon, cut(oval(22, 24, 17, 17), oval(31, 20.4, 14, 14)), line: ink);
    a.fill(shade, cut(cut(oval(22, 24, 17, 17), oval(31, 20.4, 14, 14)), oval(24, 22, 16.4, 16.4)), on: {moon});
    a.sprite(8, 21, ['i...i', '.iii.'], {'i': ink});
    a.sprite(10, 27, ['i.i', '.i.'], {'i': ink});
    a.fill(pink, oval(8.6, 25.6, 1.6, 1.2), on: {moon, shade});
    a.fill(blue, blob([(8.6, 15), (11, 8.6), (17, 3.6), (25, 2), (32, 4.4), (35.4, 11), (32.6, 11.6), (27.4, 7.6), (24.6, 8.6), (20.4, 10.4)]), line: ink);
    a.fill(
      sky,
      any([
        path([(13, 8), (18, 11)], 1.6),
        path([(18, 5), (22, 9.4)], 1.6),
        path([(24, 3), (26, 8)], 1.6),
        path([(30, 5), (29.4, 9)], 1.6),
      ]),
      on: {blue},
    );
    a.fill(white, path([(8, 15.6), (14, 12.6), (21, 9.6)], 3), line: ink);
    a.fill(white, oval(35.4, 13.4, 2.4, 2.4), line: ink);
    a.fill(white, any([oval(27, 38, 6, 5), oval(35, 35.4, 6.4, 6.4), oval(43, 38.4, 5, 4.4), box(22, 38, 47, 42.6, 2)]), line: blue);
    a.fill(
      mist,
      any([
        box(24, 41, 46, 43),
        path([(29, 38), (33, 39.4), (37, 38)], 1.2),
      ]),
      on: {white},
    );
    a.fill(moon, star(44.5, 9, 5.4, 2.6, 5), line: shade);
    a.fill(moon, pixels(26, 20, star7));
    a.fill(moon, pixels(42, 22, star7));
    a.fill(shade, pixels(33, 16, star5));
    return a;
  }),
  Design('babyElephant', const [_ink, 0xA9BBD0, 0x7F94AE, 0xD6E1EC, _pink, _rose, _white, _gold], () {
    const ink = 0, grey = 1, dark = 2, light = 3, pink = 4, rose = 5, white = 6, gold = 7;
    final a = Art(58, 48);
    a.fill(ink, path([(49, 33), (53, 35), (52.6, 39)], 1.1));
    a.fill(grey, any([oval(37, 33, 13.4, 10.4), box(25, 33, 32, 46.4, 2), box(41, 33, 48.4, 46.4, 2)]), line: ink);
    a.fill(dark, any([box(32, 41, 41, 43)]), on: {grey});
    a.fill(light, any([box(26, 44.4, 31, 46), box(42, 44.4, 47.4, 46)]), on: {grey});
    a.fill(grey, path([(16, 29), (11, 34), (6.6, 32), (5, 26), (3.6, 22)], 5), line: ink);
    a.fill(grey, oval(20, 24, 11.4, 10.6), line: ink);
    a.fill(grey, path([(17, 29), (11.4, 34), (6.8, 32)], 4.4));
    a.fill(
      dark,
      any([
        line([(9, 30), (9.4, 33)], 1),
        line([(12, 30.4), (13, 33.4)], 1),
        line([(6.4, 28), (8, 27.4)], 1),
      ]),
      on: {grey},
    );
    a.fill(grey, blob([(24, 16), (31, 12), (37, 16), (38, 25), (33, 32), (27, 31), (24, 25)]), line: ink);
    a.fill(pink, blob([(27, 18), (31, 15.4), (34.6, 18.6), (35, 25), (32, 29), (28.6, 27.6), (27, 23)]), on: {grey});
    a.sprite(14, 21, ['.ii.', 'iwii', 'iiii', 'iiii', '.ii.'], {'i': ink, 'w': white});
    a.fill(pink, oval(19.4, 28.4, 2, 1.4), on: {grey});
    a.fill(ink, path([(3.6, 21), (6, 14), (9, 9)], 1));
    a.fill(rose, heart(9.6, 6.6, 12), line: ink);
    a.dots(white, [(6, 4), (6, 5), (7, 3)]);
    a.sprite(17, 11, ['r..r..r', 'rr.r.rr', 'rrrrrrr'], {'r': gold});
    return a;
  }),
  Design('babyPram', const [_ink, _sky, _blue, _white, _gold, _pink, _rose, 0x8A7690], () {
    const ink = 0, sky = 1, blue = 2, white = 3, gold = 4, pink = 5, rose = 6, metal = 7;
    final a = Art(52, 48);
    a.fill(
      metal,
      any([
        path([(41, 24), (46, 18), (50, 16)], 1.6),
        line([(14, 32), (32, 41)], 1.4),
        line([(36, 32), (16, 41)], 1.4),
      ]),
    );
    a.fill(sky, both(oval(24, 24, 18, 15), box(0, 23, 52, 48)), line: ink);
    a.fill(blue, both(oval(24, 24, 18, 15), box(0, 34, 52, 48)), on: {sky});
    a.fill(blue, both(oval(24, 23, 18, 19), both(box(0, 0, 52, 22), cut(box(0, 0, 25, 24), box(26, 0, 52, 24)))), line: ink);
    a.fill(sky, any([both(oval(24, 23, 13.4, 19), box(0, 0, 25, 22)), both(oval(24, 23, 4, 19), box(0, 0, 25, 22))]), on: {blue});
    a.fill(blue, both(oval(24, 23, 9, 19), box(0, 0, 25, 22)), on: {sky});
    a.fill(sky, both(oval(24, 23, 4.4, 19), box(0, 0, 25, 22)), on: {blue});
    a.fill(white, any([for (var i = 0; i < 9; i++) oval(8.0 + i * 4, 24, 2, 2.4), box(6, 21.6, 42, 23.6)]), line: ink);
    a.fill(pink, any([oval(34, 17, 4.6, 4.6)]), line: ink);
    a.fill(white, both(oval(34, 17, 4.6, 4.6), box(29, 12, 39, 15)), on: {pink});
    a.sprite(31, 16, ['.i.i.', 'r...r', '..i..'], {'i': ink, 'r': rose});
    a.fill(white, any([for (var i = 0; i < 9; i++) both(oval(8.0 + i * 4, 24, 2, 2.4), box(0, 21.6, 52, 28)), box(6, 21.6, 42, 23.6)]));
    a.fill(rose, pixels(20, 28, heart7), line: ink);
    for (final x in [14.0, 34.0]) {
      a.fill(white, oval(x, 41, 5.4, 5.4), line: ink);
      a.fill(gold, ring(x, 41, 5.6, 5.6, 1.5));
      a.fill(gold, any([oval(x, 41, 1.2, 1.2)]));
    }
    return a;
  }),
  Design('babyDuck', const [0x6B4A2A, 0xFBD94F, 0xEDB02E, _white, 0xF08A3C, _sky, _blue, _pink], () {
    const ink = 0, yellow = 1, shade = 2, white = 3, beak = 4, sky = 5, blue = 6, pink = 7;
    final a = Art(54, 48);
    a.fill(yellow, blob([(14, 27), (24, 26), (34, 27.4), (42, 25), (48.4, 19.4), (49, 28), (45, 36), (36, 40), (22, 40), (12, 36), (10, 31)]), line: ink);
    a.fill(
      shade,
      both(blob([(14, 27), (24, 26), (34, 27.4), (42, 25), (48.4, 19.4), (49, 28), (45, 36), (36, 40), (22, 40), (12, 36), (10, 31)]), box(0, 35, 54, 48)),
      on: {yellow},
    );
    a.fill(yellow, oval(20, 15.4, 11, 10.6), line: ink);
    a.fill(yellow, box(13, 24, 27, 28));
    a.fill(yellow, any([oval(19, 4, 1.4, 2.6, -20), oval(22, 3.6, 1.4, 2.6, 20)]), line: ink);
    a.fill(yellow, box(17, 5, 24, 8));
    a.fill(yellow, blob([(25, 28.6), (33, 28), (41, 28.4), (38.4, 34), (31, 36), (25.6, 33.6)]), line: shade);
    a.fill(beak, blob([(11, 15), (6, 15), (2.6, 17), (5, 19), (3.4, 20.6), (7, 21.4), (11.4, 20.4)]), line: ink);
    a.fill(ink, line([(4, 18.5), (10, 18.5)], 1));
    a.sprite(14, 11, ['.ii.', 'iwii', 'iiii', 'iiii', '.ii.'], {'i': ink, 'w': white});
    a.fill(pink, oval(19.4, 19.4, 2, 1.4), on: {yellow});
    a.fill(sky, any([for (var i = 0; i < 7; i++) oval(4.0 + i * 7.6, 42, 4.6, 3.2), box(1, 41, 53, 46.6, 2)]));
    a.fill(
      blue,
      any([
        path([(4, 43), (8, 44.4), (12, 43)], 1.1),
        path([(20, 44), (24, 45.4), (28, 44)], 1.1),
        path([(37, 43), (41, 44.4), (45, 43)], 1.1),
      ]),
      on: {sky},
    );
    a.fill(white, any([oval(12, 41, 1.8, 1.8), oval(33, 40.6, 1.4, 1.4), oval(48, 40, 1.8, 1.8)]), line: blue);
    a.fill(
      sky,
      any([
        ring(42, 9, 4, 4, 1.2),
        for (final (x, y) in const [(47, 14), (34, 3)]) pixels(x, y, const ['.##.', '#..#', '#..#', '.##.']),
      ]),
    );
    a.dots(white, [(40, 7), (41, 6)]);
    return a;
  }),
  Design('babyFeet', const [_pink, _rose, _sky, _blue, _gold], () {
    const pink = 0, rose = 1, sky = 2, blue = 3, gold = 4;
    final a = Art(58, 48);
    const m = 28.5;
    void foot(bool left, int fill, int line) {
      Shape s(Shape f) => left ? f : flip(f, m);
      a.fill(fill, s(blob([(17, 15), (23, 17), (24.6, 23), (21.6, 29), (21.4, 36), (18.6, 41), (13.6, 40.6), (11.4, 35), (10.4, 26), (11.6, 18)])), line: line);
      for (final (x, y, r) in [(23.0, 8.5, 3.4), (16.0, 7.5, 2.2), (11.0, 10.0, 1.9), (7.0, 13.5, 1.7), (4.5, 18.0, 1.6)]) {
        a.fill(fill, s(oval(x, y, r, r)), line: line);
      }
    }

    foot(true, pink, rose);
    foot(false, sky, blue);
    a.fill(rose, pixels(25, 32, heart7));
    a.fill(gold, twin(any([pixels(1, 26, star7), pixels(5, 37, star5)]), m));
    return a;
  }),
  Design('babyBalloon', const [_ink, _rose, _cream, _sky, 0xB98455, 0x8C5E36, _white, _blue, _gold], () {
    const ink = 0, rose = 1, cream = 2, sky = 3, basket = 4, brown = 5, white = 6, blue = 7, gold = 8;
    final a = Art(50, 56);
    const m = 24.5;
    final body = blob([(24.5, 2), (34, 4.4), (40.4, 12), (40, 21), (34, 29.6), (28.6, 36), (20.4, 36), (15, 29.6), (9, 21), (8.6, 12), (15, 4.4)]);
    a.fill(
      ink,
      any([
        twin(line([(20, 36), (20.6, 43)], 1), m),
        line([(24.5, 36), (24.5, 43)], 1),
      ]),
    );
    a.fill(rose, body, line: ink);
    a.fill(cream, both(body, any([twin(cut(oval(m, 17, 12.4, 24), oval(m, 17, 7.6, 24)), m)])), on: {rose});
    a.fill(sky, both(body, oval(m, 17, 3.2, 24)), on: {rose});
    a.fill(
      gold,
      both(body, any([for (var i = 0; i < 12; i++) oval(9.5 + i * 3, 19 + (i.isEven ? 0.0 : 0.6), 1.7, 2.2), box(6, 15.4, 44, 18)])),
      line: ink,
      on: {rose, cream, sky},
    );
    a.fill(white, pixels(20, 5, heart9), line: ink);
    a.fill(basket, box(18.4, 43, 30.6, 52, 2), line: ink);
    a.fill(
      brown,
      any([
        for (var r = 0; r < 3; r++)
          for (var k = 0; k < 7; k++) box(18.0 + k * 2 + (r % 2), 45.0 + r * 2, 19.0 + k * 2 + (r % 2), 46.0 + r * 2),
      ]),
      on: {basket},
    );
    a.fill(brown, box(17.4, 42.4, 31.6, 44.4), line: ink);
    for (final (x, y) in [(6.0, 38.0), (42.0, 44.0)]) {
      a.fill(white, any([oval(x - 3, y + 1, 3, 2.4), oval(x + 1, y - 0.6, 3.4, 3.6), oval(x + 4.6, y + 1, 2.6, 2.2)]), line: blue);
    }
    return a;
  }),
  Design('babyWhale', const [0x34506B, 0x6FA8CF, 0x4B84AE, 0xE4F1F8, _white, _pink, _sky, _rose], () {
    const ink = 0, body = 1, deep = 2, belly = 3, white = 4, pink = 5, spray = 6, rose = 7;
    final a = Art(56, 49);
    final whale = blob([
      (4, 31),
      (7, 21.6),
      (17, 16),
      (28, 17),
      (37, 22),
      (43, 24),
      (46, 22),
      (49.4, 25),
      (46.6, 34),
      (39, 41),
      (27, 44.6),
      (13, 43.6),
      (5.6, 39),
    ]);
    a.fill(
      body,
      any([
        blob([(48, 26), (42.4, 20.6), (40.4, 14), (45.4, 14), (49, 19)]),
        blob([(47, 26), (49, 19), (54.4, 16), (54.6, 22), (50, 27)]),
      ]),
      line: ink,
    );
    a.fill(body, whale, line: ink);
    a.fill(body, oval(47, 24.4, 2.6, 2.4));
    a.fill(belly, both(whale, cut(box(0, 32.6, 56, 49), oval(30, 27, 26, 9))), on: {body});
    a.fill(
      body,
      any([
        for (var i = 0; i < 5; i++) path([(12.0 + i * 5, 37.6), (12.6 + i * 5, 41), (14.4 + i * 5, 44)], 1),
      ]),
      on: {belly},
    );
    a.fill(deep, path([(9, 20.6), (18, 17.6), (28, 18.6), (36, 23)], 1.6), on: {body});
    a.fill(deep, blob([(25, 34), (31, 35), (35, 40), (30, 41), (26, 38.6)]), line: ink);
    a.sprite(12, 24, ['.ii.', 'iwii', 'iiii', 'iiii', '.ii.'], {'i': ink, 'w': white});
    a.fill(pink, oval(19, 30.4, 2, 1.4), on: {body});
    a.sprite(7, 30, ['i....i', '.iiii.'], {'i': ink});
    a.fill(spray, twin(path([(20.5, 15), (20.5, 11), (17, 7.6), (13, 9.4)], 2.2), 20.5));
    a.fill(rose, pixels(17, 0, heart7));
    a.fill(spray, twin(oval(11.5, 13, 1.1, 1.4), 20.5));
    return a;
  }),
];
