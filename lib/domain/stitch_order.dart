import 'dart:convert';
import 'dart:typed_data';

import 'grid.dart';

/// Aynı gün işlenen hücreler, işlenme sırasıyla.
class StitchDay {
  const StitchDay(this.day, this.cells);

  /// Yerel takvim günü ([StitchOrder.dayOf]).
  final int day;
  final List<int> cells;

  /// Yalnız tarih kısmı anlamlıdır.
  DateTime get date => DateTime.utc(1970).add(Duration(days: day));
}

/// İlmeklerin hangi sırayla ve hangi gün işlendiği (ilerleme videosu için). Sonradan geri getirilemeyeceğinden
/// işaretlendiği anda tutulur. Kaybı veya bozulması ilerlemeyi etkilemez.
///
/// Her yeni işaret hücreye artan bir numara verir. İşaret kalkınca numara silinmez, yalnız sayılmaz: geri alınan
/// hücre kendiliğinden eski yerine döner. Bu yüzden geri alma ve yineleme [mark] çağırmaz.
class StitchOrder {
  StitchOrder(this.length);

  final int length;

  /// Hücre → sıra numarası. 0: sırası bilinmiyor. İlk işarete kadar yer tutmaz.
  Uint32List? _rank;
  int _next = 1;

  /// Gün değişen yerler: (o günün ilk sıra numarası, gün).
  final List<(int, int)> _days = [];

  static const int _version = 1;
  static const int _maxDay = 200000;

  /// Yerel takvim günü: 1970-01-01'den bu yana gün sayısı.
  static int dayOf(DateTime t) {
    final d = t.toLocal();
    return DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
  }

  /// Kullanıcı [cells] hücrelerini şimdi işledi. Yeniden işlenen hücre sona geçer.
  void mark(Iterable<int> cells, DateTime at) {
    // Defalarca işaretlenip kaldırılan desende numaralar sınırsız büyümesin.
    if (_next > 4 * length) _renumber();
    _append(cells, dayOf(at));
  }

  void _append(Iterable<int> cells, int day) {
    final rank = _rank ??= Uint32List(length);
    for (final i in cells) {
      if (_days.isEmpty || _days.last.$2 != day) _days.add((_next, day));
      rank[i] = _next++;
    }
  }

  void _renumber() {
    final days = _collect(null);
    _rank?.fillRange(0, length, 0);
    _next = 1;
    _days.clear();
    for (final d in days) {
      _append(d.cells, d.day);
    }
  }

  /// İşlenmiş hücrelerden en az birinin sırası biliniyor mu?
  bool knows(BitMask done) {
    final rank = _rank;
    if (rank == null) return false;
    for (var i = 0; i < length; i++) {
      if (rank[i] != 0 && done[i]) return true;
    }
    return false;
  }

  /// İşlenmiş ([done]) hücreler, işlenme sırasıyla. Sırası bilinmeyenler (eski kayıt) burada yoktur.
  List<StitchDay> timeline(BitMask done) => _collect(done);

  List<StitchDay> _collect(BitMask? done) {
    final rank = _rank;
    if (rank == null) return const [];
    // Numaralar benzersizdir: karşılaştırarak sıralamak yerine her hücre kendi numarasının yerine konur.
    final byRank = Int32List(_next);
    for (var i = 0; i < length; i++) {
      if (rank[i] != 0 && (done == null || done[i])) byRank[rank[i]] = i + 1;
    }
    final out = <StitchDay>[];
    for (var k = 0; k < _days.length; k++) {
      final (from, day) = _days[k];
      final to = k + 1 < _days.length ? _days[k + 1].$1 : _next;
      // Aradaki günün bütün işaretleri kalktıysa aynı gün ikinci kez başlamaz.
      final cells = out.isNotEmpty && out.last.day == day ? out.last.cells : <int>[];
      for (var r = from; r < to; r++) {
        if (byRank[r] != 0) cells.add(byRank[r] - 1);
      }
      if (cells.isNotEmpty && (out.isEmpty || !identical(out.last.cells, cells))) out.add(StitchDay(day, cells));
    }
    return out;
  }

  StitchOrder copy() {
    final out = StitchOrder(length);
    final rank = _rank;
    if (rank != null) out._rank = Uint32List.fromList(rank);
    out._next = _next;
    out._days.addAll(_days);
    return out;
  }

  // ------------------------------------------------------------- saklama

  /// Yalnız [done] hücreleri, sırayla. Ardışık hücreler arasındaki fark yazılır; aynı fark yineleniyorsa (satır
  /// boyunca sürükleme) sayısıyla birlikte tek kayıt olur. Kayıt yoksa boş döner.
  Uint8List encode(BitMask done) {
    final days = timeline(done);
    if (days.isEmpty) return Uint8List(0);
    final out = BytesBuilder()..addByte(_version);
    void number(int v) {
      while (v >= 0x80) {
        out.addByte((v & 0x7F) | 0x80);
        v >>= 7;
      }
      out.addByte(v);
    }

    var day = 0, cell = 0;
    for (final d in days) {
      number(_zigzag(d.day - day));
      number(d.cells.length);
      day = d.day;
      for (var k = 0; k < d.cells.length;) {
        final delta = d.cells[k] - cell;
        var run = 0;
        while (k < d.cells.length && d.cells[k] - cell == delta) {
          cell = d.cells[k++];
          run++;
        }
        number(_zigzag(delta) * 2 + (run > 1 ? 1 : 0));
        if (run > 1) number(run - 2);
      }
    }
    return out.takeBytes();
  }

  /// Bozuk kayıt boş sayılır: işleme sırasının kaybı deseni açılmaz yapmaz.
  static StitchOrder decode(Uint8List bytes, int length) {
    final out = StitchOrder(length);
    if (bytes.isEmpty) return out;
    var at = 0;
    int byte() => at < bytes.length ? bytes[at++] : throw const FormatException('İşleme sırası eksik');
    int number() {
      var v = 0;
      for (var shift = 0; shift < 28; shift += 7) {
        final b = byte();
        v += (b & 0x7F) << shift;
        if (b < 0x80) return v;
      }
      throw const FormatException('İşleme sırası bozuk');
    }

    void check(bool ok) => ok ? null : throw const FormatException('İşleme sırası bozuk');
    try {
      check(byte() == _version);
      var day = 0, cell = 0, total = 0;
      while (at < bytes.length) {
        day += _unzigzag(number());
        final count = number();
        total += count;
        check(day >= 0 && day <= _maxDay && count > 0 && total <= length);
        final cells = <int>[];
        while (cells.length < count) {
          final v = number();
          final run = v.isOdd ? number() + 2 : 1;
          check(cells.length + run <= count);
          final delta = _unzigzag(v >> 1);
          for (var k = 0; k < run; k++) {
            cell += delta;
            check(cell >= 0 && cell < length);
            cells.add(cell);
          }
        }
        out._append(cells, day);
      }
      return out;
    } on FormatException {
      return StitchOrder(length);
    }
  }

  static StitchOrder fromJson(Object? j, int length) {
    if (j is! String) return StitchOrder(length);
    try {
      return decode(base64Decode(j), length);
    } on FormatException {
      return StitchOrder(length);
    }
  }

  static int _zigzag(int v) => v >= 0 ? v * 2 : -v * 2 - 1;
  static int _unzigzag(int v) => v.isEven ? v >> 1 : -((v + 1) >> 1);
}
