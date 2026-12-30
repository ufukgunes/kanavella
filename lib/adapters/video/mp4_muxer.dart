import 'dart:convert';
import 'dart:typed_data';

/// Tarayıcının verdiği H.264 karelerini MP4 dosyasına koyar (telefonda bunu işletim sistemi yapar).
/// Tek görüntü izi, sabit kare hızı, her kare gösterildiği sırada; ses ve başka bilgi yoktur.
class Mp4Muxer {
  Mp4Muxer({required this.width, required this.height, required this.fps});

  final int width;
  final int height;
  final int fps;

  final List<Uint8List> _samples = [];
  final List<int> _keyFrames = []; // 1'den başlar
  Uint8List? _sps;
  Uint8List? _pps;

  int get frames => _samples.length;

  /// Kareyi ekler. [annexB]: başlangıç kodlarıyla ayrılmış NAL birimleri. Dosyada her birimin önüne uzunluğu
  /// yazılır, ayar birimleri (SPS, PPS) başlığa taşınır.
  void add(Uint8List annexB, {required bool key}) {
    final out = BytesBuilder(copy: false);
    for (final nal in _split(annexB)) {
      switch (nal[0] & 0x1F) {
        case 7:
          _sps ??= Uint8List.fromList(nal);
        case 8:
          _pps ??= Uint8List.fromList(nal);
        case 9: // erişim birimi ayırıcısı; MP4'te kare sınırı zaten belli
          break;
        default:
          out
            ..add(_u32(nal.length))
            ..add(nal);
      }
    }
    if (key) _keyFrames.add(_samples.length + 1);
    _samples.add(out.toBytes());
  }

  static Iterable<Uint8List> _split(Uint8List b) sync* {
    int? start;
    for (var i = 0; i + 2 < b.length; i++) {
      if (b[i] != 0 || b[i + 1] != 0 || b[i + 2] != 1) continue;
      if (start != null) yield* _unit(b, start, i);
      start = i + 3;
      i += 2;
    }
    if (start != null) yield* _unit(b, start, b.length);
  }

  /// Birimin sonundaki sıfırlar sonraki başlangıç koduna (00 00 00 01) aittir.
  static Iterable<Uint8List> _unit(Uint8List b, int from, int to) sync* {
    while (to > from && b[to - 1] == 0) {
      to--;
    }
    if (to > from) yield Uint8List.sublistView(b, from, to);
  }

  Uint8List finish() {
    final sps = _sps, pps = _pps;
    if (_samples.isEmpty || sps == null || sps.length < 4 || pps == null) throw const FormatException('Video akışı eksik');
    const scale = 90000; // zaman birimi: 30 kare/sn tam sayıya düşer
    final delta = scale ~/ fps, duration = delta * _samples.length;

    // avcC: çözücünün ayarları.
    final config = _box('avcC', [
      [1, sps[1], sps[2], sps[3], 0xFF, 0xE1],
      _u16(sps.length),
      sps,
      [1],
      _u16(pps.length),
      pps,
      // High ve üstü profillerde renk örnekleme bilgisi: 4:2:0, 8 bit.
      if (sps[1] >= 100) [0xFD, 0xF8, 0xF8, 0],
    ]);
    final entry = _box('avc1', [
      [0, 0, 0, 0, 0, 0, ..._u16(1)],
      Uint8List(16),
      _u16(width),
      _u16(height),
      _u32(0x00480000), // 72 dpi
      _u32(0x00480000),
      _u32(0),
      _u16(1),
      Uint8List(32),
      _u16(24),
      [0xFF, 0xFF],
      config,
      // BT.709, sınırlı aralık (I420Frame ile aynı).
      _box('colr', [
        ascii.encode('nclx'),
        _u16(1),
        _u16(1),
        _u16(1),
        [0],
      ]),
    ]);
    const matrix = [0x00010000, 0, 0, 0, 0x00010000, 0, 0, 0, 0x40000000];

    // Örneklerin dosyadaki yeri başlığın uzunluğuna bağlıdır; uzunluk yere göre değişmediğinden iki kez kurulur.
    Uint8List moov(int offset) => _box('moov', [
      _full('mvhd', 0, [
        _u32(0),
        _u32(0),
        _u32(scale),
        _u32(duration),
        _u32(0x00010000),
        _u16(0x0100),
        Uint8List(10),
        for (final v in matrix) _u32(v),
        Uint8List(24),
        _u32(2),
      ]),
      _box('trak', [
        _full('tkhd', 3, [
          _u32(0),
          _u32(0),
          _u32(1),
          _u32(0),
          _u32(duration),
          Uint8List(16),
          for (final v in matrix) _u32(v),
          _u32(width << 16),
          _u32(height << 16),
        ]),
        _box('mdia', [
          _full('mdhd', 0, [_u32(0), _u32(0), _u32(scale), _u32(duration), _u16(0x55C4), _u16(0)]),
          _full('hdlr', 0, [
            _u32(0),
            ascii.encode('vide'),
            Uint8List(12),
            [0],
          ]),
          _box('minf', [
            _full('vmhd', 1, [Uint8List(8)]),
            _box('dinf', [
              _full('dref', 0, [_u32(1), _full('url ', 1, const [])]),
            ]),
            _box('stbl', [
              _full('stsd', 0, [_u32(1), entry]),
              _full('stts', 0, [_u32(1), _u32(_samples.length), _u32(delta)]),
              _full('stss', 0, [_u32(_keyFrames.length), for (final k in _keyFrames) _u32(k)]),
              _full('stsc', 0, [_u32(1), _u32(1), _u32(_samples.length), _u32(1)]),
              _full('stsz', 0, [_u32(0), _u32(_samples.length), for (final s in _samples) _u32(s.length)]),
              _full('stco', 0, [_u32(1), _u32(offset)]),
            ]),
          ]),
        ]),
      ]),
    ]);

    final head = _box('ftyp', [ascii.encode('isom'), _u32(0x200), ascii.encode('isomiso2avc1mp41')]);
    final data = _samples.fold(0, (n, s) => n + s.length);
    // Başlık öne konur: dosya tamamı inmeden oynatılabilir.
    final out = BytesBuilder(copy: false)
      ..add(head)
      ..add(moov(head.length + moov(0).length + 8))
      ..add(_u32(data + 8))
      ..add(ascii.encode('mdat'));
    _samples.forEach(out.add);
    return out.toBytes();
  }

  static Uint8List _box(String type, List<List<int>> parts) {
    final n = parts.fold(8, (n, p) => n + p.length);
    final out = Uint8List(n)
      ..setAll(0, _u32(n))
      ..setAll(4, ascii.encode(type));
    var at = 8;
    for (final p in parts) {
      out.setAll(at, p);
      at += p.length;
    }
    return out;
  }

  static Uint8List _full(String type, int flags, List<List<int>> parts) => _box(type, [_u32(flags), ...parts]);

  static Uint8List _u16(int v) => Uint8List(2)..buffer.asByteData().setUint16(0, v);
  static Uint8List _u32(int v) => Uint8List(4)..buffer.asByteData().setUint32(0, v);
}
