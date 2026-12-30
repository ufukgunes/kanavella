import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../adapters/file_adapter.dart';
import '../../app/film_export.dart';
import '../../app/project_controller.dart';
import '../../app/scope.dart';
import '../../domain/access.dart';
import '../../domain/progress_film.dart';
import '../../renderer/film_renderer.dart';
import '../../renderer/pattern_view.dart';
import '../widgets/common.dart';
import '../widgets/film_player.dart';
import '../widgets/paywall.dart';
import '../widgets/screen_awake.dart';

/// İlerleme videosu: izleme, kaydetme ve paylaşma (şartname §13 E21). İzlemek her uzunlukta ücretsizdir.
class FilmScreen extends StatefulWidget {
  const FilmScreen({super.key, required this.controller});
  final ProjectController controller;

  static Future<void> open(BuildContext context, ProjectController c) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => FilmScreen(controller: c)));

  @override
  State<FilmScreen> createState() => _FilmScreenState();
}

class _FilmScreenState extends State<FilmScreen> {
  // Ekran döner veya genişlerse oynatıcı yer değiştirir; kaldığı yer korunur.
  final GlobalKey _player = GlobalKey();
  late final PatternPaintData _data;
  late final ProgressFilm _film;
  late String Function(int shown) _caption;
  bool _tall = false;
  bool _showCaption = true;

  /// Seçilmediyse ücretsizde örnek, Pro'da en kısa tam uzunluk.
  int? _seconds;

  /// Bu cihaz video dosyası üretebiliyor mu. Tarayıcının yanıtı birkaç saniye sürebilir; o sırada düğmeler açıktır.
  bool _canSave = true;

  /// Dosya hazırlanıyor ya da sistemin kaydetme/paylaşma penceresi açık; seçenekler o sırada değişmez.
  bool _busy = false;

  /// Dosya hazırlanırken biten oran.
  double? _progress;
  bool _cancelled = false;

  /// Son hazırlanan dosya ve seçenekleri: kaydettikten sonra paylaşmak yeniden hazırlatmaz.
  (Object, Uint8List)? _file;

  @override
  void initState() {
    super.initState();
    final rev = widget.controller.rev;
    _data = PatternPaintData(grid: rev.grid, colors: [for (final p in rev.palette) p.thread.rgb], symbols: const [], gridVersion: widget.controller.version);
    _film = ProgressFilm(grid: rev.grid, progress: rev.progress, order: rev.order);
    AppScope.read(context).video.available().catchError((Object _) => false).then((v) {
      if (mounted) setState(() => _canSave = v);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final l = context.l, locale = Localizations.localeOf(context).toString();
    final date = DateFormat.yMMMd(locale), number = NumberFormat.decimalPattern(locale);
    _caption = (shown) {
      final day = _film.dayAt(shown), percent = l.filmPercent(number.format(_film.percentAt(shown)));
      return day == null ? percent : '${date.format(day)} · $percent';
    };
  }

  Future<void> _export(int seconds, {required bool share}) async {
    final app = AppScope.read(context);
    final l = context.l;
    if (seconds != ProgressFilm.sampleSeconds && !app.limits.fullVideo) {
      final choice = await showPaywall(context, reasons: const [ProReason.video]);
      if (choice != PaywallChoice.purchased || !app.limits.fullVideo || !mounted) return;
    }
    final options = (_tall, _showCaption, seconds, app.limits.fullVideo);
    setState(() {
      _busy = true;
      _cancelled = false;
      if (_file?.$1 != options) {
        _file = null;
        _progress = 0;
      }
    });
    try {
      if (_file == null) {
        final Uint8List? made;
        try {
          final (w, h) = ProgressFilm.sizeFor(tall: _tall, full: app.limits.fullVideo);
          made = await exportFilm(
            await FilmRenderer.create(_data, _film, width: w, height: h, caption: _showCaption ? _caption : null),
            video: app.video,
            seconds: seconds,
            onProgress: (v) {
              if (mounted) setState(() => _progress = v);
            },
            cancelled: () => _cancelled || !mounted,
          );
        } on UnsupportedError {
          if (mounted) setState(() => _canSave = false);
          return;
        } catch (_) {
          if (mounted) showSnack(context, l.filmFailed);
          return;
        }
        if (made == null || !mounted) return;
        _file = (options, made);
        setState(() => _progress = null);
      }
      final name = '${safeFileName(widget.controller.project.name)}.mp4';
      if (share) {
        await app.files.share(_file!.$2, name, 'video/mp4');
      } else if (await app.files.save(_file!.$2, name, 'video/mp4') && mounted) {
        showSnack(context, l.filmSaved);
      }
    } catch (e) {
      if (mounted) showSnack(context, l.errorGeneric('$e'));
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _progress = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final full = AppScope.of(context).limits.fullVideo;
    final small = Theme.of(context).textTheme.bodySmall;
    final seconds = _seconds ?? (full ? ProgressFilm.fullSeconds.first : ProgressFilm.sampleSeconds);
    final progress = _progress, busy = _busy;
    final wide = isWide(context);
    final player = FilmPlayer(
      key: _player,
      data: _data,
      film: _film,
      seconds: seconds,
      tall: _tall,
      caption: _caption,
      showCaption: _showCaption,
      maxHeight: wide ? null : MediaQuery.sizeOf(context).height * 0.5,
      paused: busy,
    );
    final options = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final (tall, label) in [(false, l.filmSquare), (true, l.filmTall)])
              ChoiceChip(label: Text(label), selected: _tall == tall, onSelected: busy ? null : (_) => setState(() => _tall = tall)),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final s in [ProgressFilm.sampleSeconds, ...ProgressFilm.fullSeconds])
              ChoiceChip(
                label: Text(
                  full
                      ? l.filmSeconds(s)
                      : s == ProgressFilm.sampleSeconds
                      ? l.filmSample(s)
                      : '${l.filmSeconds(s)} · Pro',
                ),
                selected: seconds == s,
                onSelected: busy ? null : (_) => setState(() => _seconds = s),
              ),
          ],
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l.filmCaption),
          value: _showCaption,
          onChanged: busy ? null : (v) => setState(() => _showCaption = v),
        ),
        const SizedBox(height: 4),
        if (!_canSave)
          NoticeBox(text: l.filmUnsupported)
        else ...[
          // Tarayıcıda paylaşım indirmeye düşer; aynı işi yapan iki düğme gösterilmez.
          if (!kIsWeb) ...[
            FilledButton.icon(onPressed: busy ? null : () => _export(seconds, share: true), icon: const Icon(Icons.ios_share), label: Text(l.share)),
            const SizedBox(height: 8),
          ],
          OutlinedButton.icon(onPressed: busy ? null : () => _export(seconds, share: false), icon: const Icon(Icons.save_alt), label: Text(l.saveToDevice)),
          if (progress != null) ...[
            const SizedBox(height: 12),
            ExcludeSemantics(child: LinearProgressIndicator(value: progress == 0 ? null : progress)),
            Row(
              children: [
                Expanded(
                  child: Semantics(liveRegion: true, child: Text(l.filmPreparing, style: small)),
                ),
                IconButton(tooltip: l.cancel, icon: const Icon(Icons.close), onPressed: () => setState(() => _cancelled = true)),
              ],
            ),
          ],
          if (!full) ...[const SizedBox(height: 12), Text(l.filmFreeNote(ProgressFilm.sampleSeconds), style: small)],
        ],
        const SizedBox(height: 12),
        Text(l.filmHint, style: small),
        if (_film.before.isNotEmpty) ...[const SizedBox(height: 8), Text(l.filmEarlier(fmtNum(context, _film.before.length)), style: small)],
      ],
    );
    return ScreenAwake(
      enabled: progress != null,
      child: Scaffold(
        appBar: AppBar(title: Text(l.filmTitle)),
        body: SafeArea(
          child: wide
              ? Row(
                  children: [
                    SizedBox(
                      width: 340,
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: SingleChildScrollView(padding: const EdgeInsets.all(16), child: options),
                      ),
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(
                      child: Padding(padding: const EdgeInsets.all(16), child: player),
                    ),
                  ],
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(children: [player, const SizedBox(height: 8), options]),
                ),
        ),
      ),
    );
  }
}
