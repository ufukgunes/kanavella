import 'art.dart';
import 'design.dart';

const _ink = 0x3B2A2B, _white = 0xFFFFFF, _pink = 0xF2A9B4, _red = 0xC8364A, _gold = 0xE8B23A;

/// Evcil hayvanlar.
final petDesigns = <Design>[
  Design('petCat', const [_ink, 0xE8954A, 0xC26F2C, 0xF6C48C, _white, _pink, _red, _gold], () {
    const ink = 0, coat = 1, dark = 2, light = 3, white = 4, pink = 5, red = 6, gold = 7;
    final a = Art(46, 50);
    const m = 20.5;
    a.fill(coat, path([(30, 43), (38, 43), (41, 35), (37, 28)], 5), line: ink);
    a.fill(light, path([(39.5, 33), (37, 28)], 5), on: {coat});
    a.fill(coat, blob([(20.5, 24), (30, 30), (33.5, 41), (30, 47), (20.5, 48), (11, 47), (7.5, 41), (11, 30)]), line: ink);
    a.fill(white, oval(m, 38, 5.6, 8), on: {coat});
    for (final y in [33.0, 37.0, 41.0]) {
      a.fill(dark, twin(poly([(7, y), (12.5, y + 1), (7, y + 2)]), m), on: {coat});
    }
    a.fill(white, twin(oval(15, 46.5, 4, 2.4), m), line: ink);
    a.fill(coat, twin(poly([(7, 17), (6.5, 2), (18, 8)]), m), line: ink);
    a.fill(pink, twin(poly([(9, 13), (8.7, 5.5), (14.5, 9)]), m), on: {coat});
    a.fill(coat, oval(m, 17, 14, 11), line: ink);
    a.fill(dark, any([box(19.6, 6, 21.4, 11), twin(box(16, 6, 17, 10), m)]), on: {coat});
    a.fill(dark, twin(any([box(6, 16, 9.4, 17), box(6, 19, 10, 20)]), m), on: {coat});
    a.fill(white, any([twin(oval(17.7, 22.4, 4, 3.4), m), oval(m, 24, 4, 3)]), on: {coat});
    a.eyes(m, 12, 14, ink: ink, light: white);
    a.sprite(18, 20, ['.ppp.', '..p..', '..i..', 'ii.ii'], {'p': pink, 'i': ink});
    a.fill(red, both(oval(m, 22, 13, 7.4), box(10, 26, 31, 30)), on: {coat, white, ink});
    a.fill(gold, oval(m, 30.5, 2, 2), line: ink);
    return a;
  }),
  Design('petDog', const [_ink, 0xD9A066, 0x8A5633, _white, 0xE9D9C4, 0xE86F7F, 0x3D7FB5, _gold], () {
    const ink = 0, tan = 1, brown = 2, white = 3, shade = 4, tongue = 5, blue = 6, gold = 7;
    final a = Art(46, 50);
    const m = 22.5;
    a.fill(tan, path([(31, 42), (38, 39), (41, 32)], 4.4), line: ink);
    a.fill(white, path([(40.2, 34), (41, 32)], 4.4), on: {tan});
    a.fill(tan, blob([(22.5, 26), (31, 31), (34.5, 41), (31, 47.5), (22.5, 48.5), (14, 47.5), (10.5, 41), (14, 31)]), line: ink);
    a.fill(white, oval(m, 37, 6.4, 11), on: {tan});
    a.fill(shade, both(oval(m, 37, 6.4, 11), box(0, 44, 46, 50)), on: {white});
    a.fill(white, twin(oval(16.5, 47, 4.4, 2.4), m), line: ink);
    a.fill(tan, blob([(22.5, 4.5), (31.5, 7.5), (34.5, 16), (32, 25), (22.5, 29.5), (13, 25), (10.5, 16), (13.5, 7.5)]), line: ink);
    a.fill(
      white,
      any([
        poly([(20.6, 4), (24.4, 4), (25.6, 18), (19.4, 18)]),
        oval(m, 22.5, 7.6, 6),
      ]),
      on: {tan},
    );
    a.fill(shade, both(oval(m, 22.5, 7.6, 6), cut(box(0, 24, 46, 32), oval(m, 20.5, 7, 6))), on: {white});
    a.fill(brown, twin(blob([(13.5, 6), (8, 7), (4.5, 14), (3.5, 23), (6.5, 28), (10.5, 25), (12, 17), (14.5, 11)]), m), line: ink);
    a.fill(brown, oval(28.4, 14.6, 3.6, 4), on: {tan});
    a.eyes(m, 15, 12, ink: ink, light: white);
    a.fill(ink, blob([(19.4, 18.6), (22.5, 18), (25.6, 18.6), (24, 21.4), (22.5, 22), (21, 21.4)]));
    a.fill(tongue, box(20.9, 24.5, 24.1, 29.5, 1.5), line: ink);
    a.sprite(17, 22, ['.....i.....', 'i....i....i', '.iiii.iiii.'], {'i': ink});
    a.fill(blue, both(oval(m, 25, 14, 7.6), box(12, 30.5, 33, 34)), on: {tan, white, shade, ink});
    a.fill(gold, oval(m, 34.5, 2, 2), line: ink);
    return a;
  }),
  Design('petRabbit', const [_ink, 0xC9C3C6, 0x9A9199, 0xF4F0F0, _pink, 0xEE8534, 0xC55F1E, 0x5E9B48], () {
    const ink = 0, grey = 1, dark = 2, white = 3, pink = 4, orange = 5, rust = 6, green = 7;
    final a = Art(42, 54);
    const m = 20.5;
    a.fill(white, oval(32.5, 44, 4, 4), line: ink);
    a.fill(grey, blob([(20.5, 28), (28.5, 33), (32, 43), (29, 50), (20.5, 51.5), (12, 50), (9, 43), (12.5, 33)]), line: ink);
    a.fill(white, oval(m, 41, 6, 8), on: {grey});
    a.fill(dark, twin(path([(28.5, 41), (25.6, 44), (26.6, 48)], 1.1), m), on: {grey});
    a.fill(white, twin(oval(14.6, 50.2, 4.6, 2.2), m), line: ink);
    a.fill(grey, twin(blob([(15.5, 18), (11.6, 12), (10.4, 4), (13.2, 1.5), (16.6, 5), (18.6, 14)]), m), line: ink);
    a.fill(pink, twin(blob([(15.8, 16), (13.4, 10), (12.6, 5), (13.8, 4), (15.6, 8), (17, 14)]), m), on: {grey});
    a.fill(grey, oval(m, 23.5, 11, 9.4), line: ink);
    a.fill(white, any([twin(oval(17.8, 27.4, 3.6, 3), m), oval(m, 28.6, 3.6, 2.6), oval(m, 18, 1.8, 4)]), on: {grey});
    a.eyes(m, 12, 20, ink: ink, light: white);
    a.fill(pink, twin(oval(12.2, 26.5, 1.8, 1.2), m), on: {grey});
    a.sprite(18, 25, ['.ppp.', '..p..', '..i..', 'ii.ii'], {'p': pink, 'i': ink});
    a.fill(green, any([leaf(20.5, 35, -110, 5, 2.6), leaf(20.5, 35, -70, 5, 2.6), leaf(20.5, 35, -90, 5.5, 2.6)]));
    a.fill(orange, blob([(17.4, 35.6), (20.5, 34.6), (23.6, 35.6), (22.4, 41), (20.5, 46.5), (18.6, 41)]), line: ink);
    a.fill(rust, any([box(18, 37, 20, 38), box(21.4, 39, 23, 40), box(18.6, 41, 20, 42)]), on: {orange});
    a.fill(grey, twin(oval(15.4, 38.4, 3.4, 2.2, 20), m), line: ink);
    return a;
  }),
  Design('petBudgie', const [_ink, 0x6CB944, 0x3F8A35, 0xF6DC4E, 0xFFF6C4, 0x4A7FC1, 0xE9A13B, 0x8B5E3C, 0x6A4329], () {
    const ink = 0, green = 1, dark = 2, yellow = 3, pale = 4, blue = 5, beak = 6, wood = 7, bark = 8;
    final a = Art(46, 56);
    const m = 22.5;
    a.fill(blue, poly([(19, 38), (26, 38), (24.4, 54), (22.5, 55.4), (20.6, 54)]), line: ink);
    a.fill(dark, box(22, 40, 23, 54), on: {blue});
    a.fill(wood, path([(1, 43.5), (14, 41.8), (30, 42.6), (45, 40.4)], 4), line: ink);
    a.fill(bark, any([box(3, 43, 9, 44), box(33, 42, 40, 43), box(11, 41, 14, 42), box(29, 41, 32, 42)]), on: {wood});
    a.fill(green, any([leaf(6, 42, -120, 8, 4.4), leaf(39, 39.5, -50, 8, 4.4), leaf(37, 43, 60, 7, 4)]), line: ink);
    a.fill(green, blob([(22.5, 16), (30.5, 21), (32, 30), (28, 39), (22.5, 41.5), (17, 39), (13, 30), (14.5, 21)]), line: ink);
    a.fill(yellow, twin(blob([(14.4, 20), (11, 26), (12, 34), (16.4, 38.6), (17.4, 30), (17, 22)]), m), line: ink);
    for (var r = 0; r < 6; r++) {
      a.fill(ink, twin(box(11 + (r.isEven ? 0.0 : 1.5), 22.0 + r * 2.6, 13 + (r.isEven ? 0.0 : 1.5), 23 + r * 2.6), m), on: {yellow});
      a.fill(ink, twin(box(14 + (r.isEven ? 0.0 : 1.5), 22.0 + r * 2.6, 16 + (r.isEven ? 0.0 : 1.5), 23 + r * 2.6), m), on: {yellow});
    }
    a.fill(
      dark,
      any([
        for (var r = 0; r < 4; r++)
          for (var k = 0; k < 3; k++) box(19.0 + k * 3 - (r % 2), 27.0 + r * 3, 20.0 + k * 3 - (r % 2), 28.0 + r * 3),
      ]),
      on: {green},
    );
    a.fill(yellow, oval(m, 12, 9.6, 9.6), line: ink);
    a.fill(pale, oval(m, 5.6, 4.6, 2.2), on: {yellow});
    for (final y in [6.0, 9.0, 12.0]) {
      a.fill(ink, twin(box(12, y, 15.4 - (y == 12 ? 1 : 0), y + 1), m), on: {yellow});
    }
    a.eyes(m, 16, 9, ink: ink, light: pale, small: true);
    a.fill(blue, twin(oval(16.4, 16.6, 1.7, 1.2), m), on: {yellow});
    a.sprite(20, 12, ['.www.', 'bbbbb', 'bbbbb', '.bbb.', '.bbb.', '..b..'], {'w': pale, 'b': beak});
    a.sprite(20, 17, ['i...i', '.i.i.', '..i..'], {'i': ink});
    a.sprite(18, 41, ['b.b...b.b', 'b.b...b.b'], {'b': beak});
    return a;
  }),
  Design('petFish', const [0x7A3414, 0xF0812B, 0xF8B45A, 0xFFE3A8, 0xD35A1C, _white, 0x8FC9E3, 0x5AA0C8, 0x5E9B48, 0x3E7A3A], () {
    const ink = 0, orange = 1, light = 2, pale = 3, deep = 4, white = 5, aqua = 6, blue = 7, green = 8, dark = 9;
    final a = Art(58, 46);
    a.fill(
      green,
      any([
        path([(50, 45), (47, 38), (51, 31), (48, 24), (51, 17)], 2.6),
        path([(8, 45), (11, 39), (7, 33), (10, 27)], 2.6),
      ]),
    );
    a.fill(
      dark,
      any([
        path([(54, 45), (56, 38), (53, 32), (55, 27)], 2.2),
        path([(3, 45), (1.8, 40), (4, 35)], 2.2),
      ]),
    );
    a.fill(light, blob([(33, 22), (40, 13), (49, 7), (52, 11), (48, 17), (47, 21), (53, 25), (53, 32), (47, 34), (40, 31)]), line: ink);
    a.fill(
      orange,
      any([
        path([(36, 20), (43, 15), (49, 10)], 1),
        path([(37, 22), (43, 21)], 1),
        path([(37, 24), (44, 27), (50, 30)], 1),
      ]),
      on: {light},
    );
    a.fill(light, blob([(15, 13), (19, 5), (27, 3.5), (32, 8), (31, 14)]), line: ink);
    a.fill(
      orange,
      any([
        path([(20, 12), (22, 6)], 1),
        path([(24, 12), (26.4, 6)], 1),
        path([(28, 13), (30, 8)], 1),
      ]),
      on: {light},
    );
    a.fill(orange, blob([(4.5, 21), (9, 14.5), (18, 11), (28, 12.6), (37, 20), (38, 23), (30, 30), (19, 33), (9.5, 29)]), line: ink);
    a.fill(light, both(oval(18, 21, 20, 14), box(0, 25, 58, 40)), on: {orange});
    a.fill(pale, both(oval(18, 21, 18, 14), box(0, 29, 58, 40)), on: {light, orange});
    a.fill(
      deep,
      any([
        for (var r = 0; r < 4; r++)
          for (var k = 0; k < 6; k++)
            path([
              (17.0 + k * 4 + (r.isEven ? 0 : 2), 14.0 + r * 3.2),
              (18.6 + k * 4 + (r.isEven ? 0 : 2), 15.4 + r * 3.2),
              (17.0 + k * 4 + (r.isEven ? 0 : 2), 16.8 + r * 3.2),
            ], 1),
      ]),
      on: {orange},
    );
    a.fill(light, blob([(19, 25), (26, 27), (29, 33), (24, 34), (18, 31)]), line: ink);
    a.fill(deep, path([(14.6, 13.4), (16.4, 20), (14, 28)], 1.1), on: {orange, light, pale});
    a.sprite(8, 17, ['.ii.', 'iwii', 'iiii', 'iiii', '.ii.'], {'i': ink, 'w': white});
    a.fill(ink, path([(4.6, 24), (7, 25.4), (9, 24.6)], 1));
    a.fill(aqua, any([ring(6, 9, 3, 3, 1.1), ring(11, 3, 2.1, 2.1, 1), ring(2.4, 3.4, 1.6, 1.6, 1)]));
    a.fill(blue, any([both(oval(20, 46, 5, 4.4), box(0, 40, 58, 46)), both(oval(38, 46, 4, 3), box(0, 40, 58, 46))]));
    a.fill(aqua, any([both(oval(27, 46, 4, 3), box(0, 40, 58, 46)), oval(18.6, 43.6, 1.2, 0.8)]));
    return a;
  }),
  Design('petHamster', const [_ink, 0xDDA15E, 0xB97A3C, _white, 0xF3E6D4, _pink, 0x4E4545, 0x8A7F7C], () {
    const ink = 0, gold = 1, dark = 2, white = 3, cream = 4, pink = 5, seed = 6, stripe = 7;
    final a = Art(46, 42);
    const m = 22.5;
    a.fill(pink, twin(oval(15, 38.8, 4, 1.8), m), line: ink);
    a.fill(gold, blob([(22.5, 6), (34, 10), (39.5, 22), (37.5, 34), (30, 38.5), (22.5, 39), (15, 38.5), (7.5, 34), (5.5, 22), (11, 10)]), line: ink);
    a.fill(gold, twin(oval(11, 8, 4.4, 4.6), m), line: ink);
    a.fill(pink, twin(oval(11.2, 8.4, 2.4, 2.6), m));
    a.fill(gold, oval(m, 17, 15.4, 11.4));
    a.fill(
      dark,
      any([
        poly([(20.6, 5), (24.4, 5), (23, 14), (22, 14)]),
        twin(path([(7.4, 25), (8.4, 31), (12, 35.4)], 1.6), m),
      ]),
      on: {gold},
    );
    a.fill(white, any([twin(oval(14.5, 22.5, 7.4, 5.6), m), oval(m, 30, 11, 9)]), on: {gold});
    a.fill(
      cream,
      any([
        both(oval(m, 30, 11, 9), box(0, 35, 46, 42)),
        twin(path([(8, 24), (12, 27.6), (18, 27)], 1.2), m),
      ]),
      on: {white},
    );
    a.fill(ink, twin(oval(15.6, 16.6, 2, 2.5), m));
    a.fill(white, twin(box(15, 15, 16, 16), m));
    a.fill(pink, twin(oval(10.4, 22, 2, 1.5), m));
    a.sprite(20, 19, ['.ppp.', '..p..', '..i..', 'ii.ii'], {'p': pink, 'i': ink});
    a.fill(seed, blob([(22.5, 25.4), (25.6, 30), (24.6, 34.4), (20.4, 34.4), (19.4, 30)]), line: ink);
    a.fill(stripe, any([box(22, 27, 23, 34), twin(box(20, 30, 21, 33), m)]), on: {seed});
    a.fill(pink, twin(oval(18, 31.4, 2.2, 1.6), m), line: ink);
    return a;
  }),
  Design('petTurtle', const [0x2F3B2A, 0x9CC26A, 0x6E9A45, 0xA9713F, 0x7D4E28, 0xD9A766, _white, 0xF08A8A, 0xF4CF52], () {
    const ink = 0, skin = 1, shade = 2, shell = 3, deep = 4, light = 5, white = 6, pink = 7, yellow = 8;
    final a = Art(58, 40);
    a.fill(skin, any([oval(22, 33, 4.4, 5), oval(43, 33, 4.4, 5)]), line: ink);
    a.fill(shade, any([box(17, 35, 48, 39)]), on: {skin});
    a.fill(skin, poly([(50, 29), (57, 32), (50, 33)]), line: ink);
    a.fill(skin, path([(19, 29), (13, 25), (10, 19)], 7), line: ink);
    a.fill(skin, oval(10, 14.5, 8, 7.2), line: ink);
    a.fill(skin, path([(17, 28), (13, 24)], 6.4));
    a.fill(shade, path([(20, 32), (15, 28.6), (12.6, 23.6)], 1.6), on: {skin});
    a.fill(shell, both(oval(34, 28, 18.4, 20), box(0, 0, 58, 28)), line: ink);
    a.fill(
      deep,
      any([
        line([(34, 7), (34, 12)], 1.2),
        line([(28, 12), (40, 12), (44, 19), (40, 26), (28, 26), (24, 19), (28, 12)], 1.3),
        line([(24, 19), (15, 20)], 1.2),
        line([(44, 19), (53, 20)], 1.2),
        line([(28, 12), (23, 9)], 1.2),
        line([(40, 12), (45, 9)], 1.2),
        line([(28, 26), (27, 28)], 1.2),
        line([(40, 26), (41, 28)], 1.2),
      ]),
      on: {shell},
    );
    a.fill(light, any([oval(34, 17, 4.4, 2.6), oval(22, 15, 1.8, 1.8), oval(46, 15, 1.8, 1.8), oval(20, 24, 1.8, 1.4), oval(48, 24, 1.8, 1.4)]), on: {shell});
    a.fill(light, box(14.4, 28.4, 53.6, 31.6, 1.6), line: ink);
    a.sprite(6, 11, ['.ii.', 'iwii', 'iiii', 'iiii', '.ii.'], {'i': ink, 'w': white});
    a.fill(pink, oval(12.5, 17, 1.6, 1.1), on: {skin});
    a.sprite(3, 17, ['i...i', '.iii.'], {'i': ink});
    for (final (x, y) in [(29, 34), (4, 34), (51, 34)]) {
      a.sprite(x, y, ['.w.', 'wyw', '.w.', '.g.', 'ggg'], {'w': pink, 'y': yellow, 'g': shade});
    }
    return a;
  }),
  Design('petPaws', const [0x5A3B3B, 0xC8364A, 0xEE8C9C, 0xE8B23A, 0xF3E6D4], () {
    const dark = 0, red = 1, pink = 2, gold = 3, bone = 4;
    final a = Art(58, 54);
    const paw = ['..x.x..', 'x.x.x.x', 'x.....x', '..xxx..', '.xxxxx.', '.xxxxx.', '..x.x..'];
    const spots = [(25, 6), (16, 0), (6, 2), (0, 10), (2, 19), (9, 27), (17, 34)];
    for (var i = 0; i < spots.length; i++) {
      final (x, y) = spots[i];
      final c = {'x': i.isEven ? red : pink};
      a.sprite(x, y, paw, c);
      if (i > 0) a.sprite(50 - x, y, paw, c);
    }
    a.sprite(25, 41, paw, {'x': pink});
    const mid = 28.5;
    a.fill(bone, any([box(21, 19.6, 36, 24.4), twin(oval(21, 18.6, 3, 3), mid), twin(oval(21, 25.4, 3, 3), mid)]), line: dark);
    a.sprite(26, 20, ['.g.g.', 'ggggg', '.ggg.', '..g..'], {'g': gold});
    return a;
  }),
];
