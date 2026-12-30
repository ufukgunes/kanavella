/// Projede işleme günlüğü: hangi gün kaç ilmek işaretlendi ve isteğe bağlı süre tutma.
///
/// Süre yalnız kullanıcı başlatınca tutulur. Unutulan sayaç sonucu bozmasın diye son işaretten
/// sonra en çok [idleCap] sayılır; [forgottenAfter] boyunca işaret gelmezse oturum biter.
class WorkLog {
  const WorkLog({this.days = const {}, this.timedSeconds = 0, this.timedStitches = 0, this.sessions = 0, this.startedAt, this.lastMarkAt, this.pending = 0});

  static const Duration idleCap = Duration(minutes: 60);
  static const Duration forgottenAfter = Duration(hours: 4);

  /// Bundan kısa oturum kaydedilmez (yanlışlıkla basma).
  static const int minSessionSeconds = 60;
  static const int maxDays = 400;

  /// Hız bundan az veriyle söylenmez.
  static const int minPaceSeconds = 30 * 60;
  static const int minPaceStitches = 50;

  /// Yerel gün (yyyy-MM-dd) → o gün işaretlenen net ilmek.
  final Map<String, int> days;
  final int timedSeconds;
  final int timedStitches;
  final int sessions;
  final DateTime? startedAt;
  final DateTime? lastMarkAt;

  /// Süren oturumda işaretlenen net ilmek.
  final int pending;

  bool get running => startedAt != null;
  bool get isEmpty => days.isEmpty && timedSeconds == 0 && !running;

  static String dayKey(DateTime t) {
    final d = t.toLocal();
    return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  int stitchesOn(DateTime day) => days[dayKey(day)] ?? 0;

  /// [now] dahil son [n] günün toplamı.
  int stitchesInLast(int n, DateTime now) {
    final d = now.toLocal();
    var sum = 0;
    for (var i = 0; i < n; i++) {
      sum += days[dayKey(DateTime(d.year, d.month, d.day - i))] ?? 0;
    }
    return sum;
  }

  /// Süre tutulan oturumlardan saat başına ilmek; veri azsa null.
  double? get pace => paceOf(timedStitches, timedSeconds);

  static double? paceOf(int stitches, int seconds) => seconds < minPaceSeconds || stitches < minPaceStitches ? null : stitches * 3600 / seconds;

  bool _forgotten(DateTime now) => running && now.difference(lastMarkAt ?? startedAt!) > forgottenAfter;

  /// Süren oturumun ekranda gösterilen süresi.
  Duration elapsed(DateTime now) => running ? _end(now).difference(startedAt!) : Duration.zero;

  DateTime _end(DateTime now) {
    final cap = (lastMarkAt ?? startedAt!).add(idleCap);
    final end = now.isBefore(cap) ? now : cap;
    return end.isBefore(startedAt!) ? startedAt! : end; // cihaz saati geri alındıysa süre eksiye düşmez
  }

  WorkLog start(DateTime now) => running && !_forgotten(now) ? this : settle(now)._copy(startedAt: now.toUtc());

  /// Oturumu bitirir. Çok kısa ya da ilmek işaretlenmemiş oturum ortalamaya katılmaz.
  WorkLog stop(DateTime now) {
    if (!running) return this;
    final seconds = _end(now).difference(startedAt!).inSeconds;
    final count = seconds >= minSessionSeconds && pending > 0;
    return WorkLog(
      days: days,
      timedSeconds: timedSeconds + (count ? seconds : 0),
      timedStitches: timedStitches + (count ? pending : 0),
      sessions: sessions + (count ? 1 : 0),
    );
  }

  /// Unutulmuş oturumu kapatır.
  WorkLog settle(DateTime now) => _forgotten(now) ? stop(now) : this;

  /// [delta] net değişim: işaretlenen artı, işareti kalkan eksi.
  WorkLog mark(int delta, DateTime now) {
    if (delta == 0) return this;
    final base = settle(now);
    final key = dayKey(now);
    final next = {...base.days};
    final v = (next[key] ?? 0) + delta;
    if (v > 0) {
      next[key] = v;
    } else {
      next.remove(key);
    }
    if (next.length > maxDays) {
      final old = next.keys.toList()..sort();
      for (final k in old.take(next.length - maxDays)) {
        next.remove(k);
      }
    }
    return base._copy(days: next, lastMarkAt: base.running ? now.toUtc() : null, pending: base.running ? base.pending + delta : 0);
  }

  /// Süren sayaç taşınmaz (yedekten gelen kopya).
  WorkLog withoutTimer() => WorkLog(days: days, timedSeconds: timedSeconds, timedStitches: timedStitches, sessions: sessions);

  WorkLog _copy({Map<String, int>? days, DateTime? startedAt, DateTime? lastMarkAt, int? pending}) => WorkLog(
    days: days ?? this.days,
    timedSeconds: timedSeconds,
    timedStitches: timedStitches,
    sessions: sessions,
    startedAt: startedAt ?? this.startedAt,
    lastMarkAt: lastMarkAt ?? this.lastMarkAt,
    pending: pending ?? this.pending,
  );

  Map<String, Object?> toJson() => {
    'days': days,
    'timedSeconds': timedSeconds,
    'timedStitches': timedStitches,
    'sessions': sessions,
    if (startedAt != null) 'startedAt': startedAt!.toIso8601String(),
    if (lastMarkAt != null) 'lastMarkAt': lastMarkAt!.toIso8601String(),
    if (pending != 0) 'pending': pending,
  };

  static final RegExp _day = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  /// Eksik veya bozuk alanlar atlanır: günlük isteğe bağlıdır, projeyi açılmaz hale getiremez.
  static WorkLog fromJson(Object? j) {
    if (j is! Map) return const WorkLog();
    int count(Object? v) => v is num && v.isFinite && v > 0 ? v.toInt() : 0;
    DateTime? time(Object? v) => v is String ? DateTime.tryParse(v) : null;
    final days = <String, int>{};
    final raw = j['days'];
    if (raw is Map) {
      raw.forEach((k, v) {
        final n = count(v);
        if (k is String && _day.hasMatch(k) && n > 0) days[k] = n;
      });
    }
    final started = time(j['startedAt']);
    final pending = j['pending'];
    return WorkLog(
      days: days,
      timedSeconds: count(j['timedSeconds']),
      timedStitches: count(j['timedStitches']),
      sessions: count(j['sessions']),
      startedAt: started,
      lastMarkAt: started == null ? null : time(j['lastMarkAt']),
      pending: started != null && pending is num && pending.isFinite ? pending.toInt() : 0,
    );
  }
}
