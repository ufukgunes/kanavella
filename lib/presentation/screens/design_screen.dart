import 'package:material_ui/material_ui.dart';

import '../../app/scope.dart';
import '../../designs/catalog.dart';
import '../../designs/compose.dart';
import '../../designs/design.dart';
import '../../designs/names.dart';
import '../../domain/access.dart';
import '../../domain/fabric.dart';
import '../../domain/project.dart';
import '../../domain/thread.dart';
import '../../pattern_engine/pixel_font.dart';
import '../widgets/common.dart';
import '../widgets/grid_preview.dart';
import '../widgets/pack_sheet.dart';
import '../widgets/paywall.dart';
import 'project_screen.dart';

/// Tek tasarım: ipliklere çevrilmiş önizleme, isteğe bağlı yazı, kumaş sıklığı ve projeye çevirme.
class DesignScreen extends StatefulWidget {
  const DesignScreen({super.key, required this.pack, required this.design});
  final DesignPack pack;
  final Design design;

  @override
  State<DesignScreen> createState() => _DesignScreenState();
}

class _DesignScreenState extends State<DesignScreen> {
  final _l1 = TextEditingController();
  final _l2 = TextEditingController();
  double _count = 14;
  bool _saving = false;

  (String, String, List<ThreadColor>)? _key;
  DesignThreads? _result;

  /// Yazı veya renk listesi değişmedikçe aynı sonuç kullanılır; önizleme her çizimde yeniden kurulmaz.
  DesignThreads? _pattern(List<ThreadColor> threads) {
    final key = (_l1.text, _l2.text, threads);
    if (_key == null || _key!.$1 != key.$1 || _key!.$2 != key.$2 || !identical(_key!.$3, key.$3) && !_sameThreads(_key!.$3, key.$3)) {
      final g = composeDesign(widget.design, [_l1.text, _l2.text]);
      _result = g == null ? null : threadsForDesign(g, widget.design.colors, threads);
    }
    _key = key;
    return _result;
  }

  static bool _sameThreads(List<ThreadColor> a, List<ThreadColor> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  void dispose() {
    _l1.dispose();
    _l2.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final app = AppScope.read(context);
    final l = context.l;
    final name = designName(widget.design.id, Localizations.localeOf(context).languageCode);
    if (!app.canCreateActiveProject) {
      final candidate = app.activeProjects.where((p) => p.countsAsActive).firstOrNull;
      final choice = await showPaywall(context, reasons: [ProReason.activeProjects], archiveCandidate: candidate);
      if (!mounted) return;
      if (choice == PaywallChoice.archiveOther && candidate != null) await app.setStatus(candidate, ProjectStatus.archived);
      if (!app.canCreateActiveProject || !mounted) return;
    }
    final r = _pattern(app.colorThreads);
    if (r == null) return;
    setState(() => _saving = true);
    try {
      final text = [_l1.text.trim(), _l2.text.trim()].where((s) => s.isNotEmpty).join(' ');
      final p = await app.createProject(
        name: text.isEmpty ? name : '$name · $text',
        kind: ProjectKind.design,
        grid: r.grid.copy(),
        palette: r.palette,
        settings: GenerationSettings(cols: r.grid.width, rows: r.grid.height, count: _count, maxColors: r.palette.length),
      );
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => ProjectScreen(projectId: p.id)));
    } catch (_) {
      if (mounted) showSnack(context, l.errorStorage);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = AppScope.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final r = _pattern(app.colorThreads);
    final bad = {...unsupportedChars(_l1.text), ...unsupportedChars(_l2.text)};
    final usable = app.canUseDesign(widget.pack, widget.design);
    final price = app.products[widget.pack.productId]?.price;
    final preview = r == null
        ? null
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 420, maxHeight: MediaQuery.sizeOf(context).height * 0.55),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: GridPreview(grid: r.grid, colors: [for (final t in r.palette) t.rgb]),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                [l.sizeLabel(r.grid.width, r.grid.height), l.colorsLabel(r.palette.length), l.stitchesLabel(fmtNum(context, r.grid.stitchCount))].join(' · '),
                textAlign: TextAlign.center,
              ),
              Text(
                l.actualSize(
                  fmtLen(context, FabricCalc.finishedCm(r.grid.width, _count), app.unit),
                  fmtLen(context, FabricCalc.finishedCm(r.grid.height, _count), app.unit),
                  unitLabel(l, app.unit),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          );
    final options = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.designText, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        TextField(
          controller: _l1,
          maxLength: 24,
          decoration: InputDecoration(labelText: l.textLine1, border: const OutlineInputBorder()),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _l2,
          maxLength: 24,
          decoration: InputDecoration(labelText: l.designLine2, border: const OutlineInputBorder()),
          onChanged: (_) => setState(() {}),
        ),
        if (bad.isNotEmpty)
          NoticeBox(text: l.unsupportedChars(bad.join(' ')), warning: true)
        else if (r == null)
          NoticeBox(text: l.designTextTooLong, warning: true),
        const SizedBox(height: 12),
        Text(l.fabricCount, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final c in kStandardCounts)
              ChoiceChip(label: Text(l.countValue(c.toInt())), selected: _count == c, onSelected: (_) => setState(() => _count = c)),
          ],
        ),
        if (r != null && r.merged > 0) ...[const SizedBox(height: 12), NoticeBox(text: l.designMerged(r.merged))],
        if (r != null && r.palette.any((t) => t.isDemo)) ...[const SizedBox(height: 12), NoticeBox(text: l.demoNotice)],
        if (!usable && !app.canPurchaseHere) ...[const SizedBox(height: 12), NoticeBox(text: l.packNoStore)],
      ],
    );
    return PurchaseNoticeListener(
      child: Scaffold(
        appBar: AppBar(title: OneLineLabel(designName(widget.design.id, lang))),
        body: isWide(context)
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 380,
                    child: SingleChildScrollView(padding: const EdgeInsets.all(16), child: options),
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(
                    child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: preview ?? const SizedBox.shrink()),
                  ),
                ],
              )
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (preview != null) ...[preview, const SizedBox(height: 16)],
                  options,
                ],
              ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: usable
                ? FilledButton.icon(onPressed: r == null || _saving ? null : _create, icon: const Icon(Icons.check), label: Text(l.createPattern))
                : FilledButton.icon(
                    onPressed: () => showPackSheet(context, widget.pack),
                    icon: const Icon(Icons.lock_open_outlined),
                    label: Text(price == null ? l.packUnlock : '${l.packUnlock} · $price'),
                  ),
          ),
        ),
      ),
    );
  }
}
