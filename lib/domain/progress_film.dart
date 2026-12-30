import 'grid.dart';
import 'stitch_order.dart';

/// İlerleme videosunun akışı: hangi karede kaç ilmek görünür (şartname §13 E21).
///
/// İlmekler işlendikleri sırayla ve sabit hızla belirir. Sırası bilinmeyenler (sıra kaydından önce işlenmiş) ilk
/// karede hazırdır. İşlenmemiş ilmekler hiç görünmez: video yalnız yapılan işi gösterir.
class ProgressFilm {
  ProgressFilm._(this.total, this.before, this.cells, this._days);

  factory ProgressFilm({required PatternGrid grid, required BitMask progress, required StitchOrder order}) {
    final known = BitMask(grid.length);
    final cells = <int>[], before = <int>[];
    final days = <(int, DateTime)>[];
    for (final d in order.timeline(progress)) {
      final from = cells.length;
      for (final i in d.cells) {
        if (grid.cells[i] == kEmptyCell) continue;
        known[i] = true;
        cells.add(i);
      }
      if (cells.length > from) days.add((from, d.date));
    }
    var total = 0;
    for (var i = 0; i < grid.length; i++) {
      if (grid.cells[i] == kEmptyCell) continue;
      total++;
      if (progress[i] && !known[i]) before.add(i);
    }
    return ProgressFilm._(total, before, cells, days);
  }

  static const int fps = 30;

  /// Süreler (saniye): ücretsiz örnek ve tam çıktı (şartname §10).
  static const int sampleSeconds = 6;
  static const List<int> fullSeconds = [15, 30, 60];

  /// Kare boyutu (piksel): kare ya da dikey (9:16); tam çıktı daha büyüktür.
  static (int, int) sizeFor({required bool tall, required bool full}) {
    final w = full ? 1080 : 720;
    return (w, tall ? w * 16 ~/ 9 : w);
  }

  /// Başta ve sonda duran kareler: başlangıç anlaşılsın, varılan yer görülsün.
  static const int _lead = 12, _tail = 48;

  /// Desendeki ilmek sayısı (yüzdenin paydası).
  final int total;

  /// Sırası bilinmeyen, videonun başında hazır duran ilmekler.
  final List<int> before;

  /// Sırası bilinen ilmekler, işlenme sırasıyla.
  final List<int> cells;

  /// (o günün [cells] içindeki ilk yeri, gün).
  final List<(int, DateTime)> _days;

  bool get isEmpty => cells.isEmpty;

  static int framesFor(int seconds) => seconds * fps;

  /// [frames] karelik videonun [frame] numaralı karesinde [cells]'in ilk kaçı görünür.
  int shownAt(int frame, int frames) {
    final moving = frames - _lead - _tail;
    return (cells.length * ((frame - _lead) / moving).clamp(0.0, 1.0)).round();
  }

  /// [shown] ilmek görünürken gösterilecek gün: son işlenen ilmeğinki, başta ilk kaydın günü.
  DateTime? dayAt(int shown) {
    DateTime? day;
    for (final (from, date) in _days) {
      if (day != null && from >= shown) break;
      day = date;
    }
    return day;
  }

  /// Desenin yüzde kaçı görünür; bitmeden 100 olmaz.
  int percentAt(int shown) => total == 0 ? 0 : (before.length + shown) * 100 ~/ total;
}
