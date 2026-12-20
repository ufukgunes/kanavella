import 'package:material_ui/material_ui.dart';

import '../../app/scope.dart';
import '../../domain/access.dart';
import '../../domain/project.dart';
import '../../domain/thread.dart';
import '../../pattern_engine/text_pattern.dart';
import '../widgets/common.dart';
import '../widgets/grid_preview.dart';
import '../widgets/paywall.dart';
import 'project_screen.dart';

/// İsim veya tarih deseni (özgün piksel yazı tipiyle).
class TextPatternScreen extends StatefulWidget {
  const TextPatternScreen({super.key});

  @override
  State<TextPatternScreen> createState() => _TextPatternScreenState();
}

class _TextPatternScreenState extends State<TextPatternScreen> {
  final _l1 = TextEditingController();
  final _l2 = TextEditingController();
  int _scale = 1;
  bool _border = true;
  ThreadColor? _text;
  ThreadColor? _bg;
  bool _saving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_text == null) {
      final threads = AppScope.read(context).colorThreads;
      // Varsayılan: katalogdaki en koyu gül/kırmızı tonuna yakın bir renk.
      _text = threads.reduce((a, b) => _dist(a.rgb, 0xA64D69) <= _dist(b.rgb, 0xA64D69) ? a : b);
    }
  }

  static int _dist(int a, int b) {
    final dr = ((a >> 16) & 255) - ((b >> 16) & 255);
    final dg = ((a >> 8) & 255) - ((b >> 8) & 255);
    final db = (a & 255) - (b & 255);
    return dr * dr + dg * dg + db * db;
  }

  @override
  void dispose() {
    _l1.dispose();
    _l2.dispose();
    super.dispose();
  }

  TextPatternSpec get _spec => TextPatternSpec(lines: [_l1.text, _l2.text], textThread: _text!, backgroundThread: _bg, scale: _scale, border: _border);

  Future<void> _create(TextPatternResult r) async {
    final app = AppScope.read(context);
    final l = context.l;
    final g = r.grid!;
    final reasons = proReasonsFor(limits: app.limits, width: g.width, height: g.height, colors: r.palette.length);
    if (reasons.isNotEmpty || !app.canCreateActiveProject) {
      // Uzun ad ücretsiz sürümde de işlenebilsin: satırlara bölünmüş sürüm önerilir.
      final fitted = reasons.contains(ProReason.size) ? fitTextToAxis(_spec, app.limits.maxAxis) : null;
      final candidate = !app.canCreateActiveProject ? app.activeProjects.where((p) => p.countsAsActive).firstOrNull : null;
      final choice = await showPaywall(
        context,
        reasons: [...reasons, if (!app.canCreateActiveProject) ProReason.activeProjects],
        offerFitToFree: fitted != null,
        archiveCandidate: reasons.isEmpty ? candidate : null,
      );
      if (!mounted) return;
      if (choice == PaywallChoice.fitToFree && fitted != null) return _create(buildTextPattern(fitted));
      if (choice == PaywallChoice.archiveOther && candidate != null) await app.setStatus(candidate, ProjectStatus.archived);
      if (proReasonsFor(limits: app.limits, width: g.width, height: g.height, colors: r.palette.length).isNotEmpty || !app.canCreateActiveProject) return;
    }
    setState(() => _saving = true);
    try {
      final name = [_l1.text.trim(), _l2.text.trim()].where((s) => s.isNotEmpty).join(' ');
      final p = await app.createProject(
        name: name.isEmpty ? l.defaultProjectName : name,
        kind: ProjectKind.text,
        grid: g,
        palette: r.palette,
        settings: GenerationSettings(cols: g.width, rows: g.height, maxColors: r.palette.length),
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
    final r = buildTextPattern(_spec);
    final grid = r.grid;
    final needsPro = grid != null && proReasonsFor(limits: app.limits, width: grid.width, height: grid.height, colors: r.palette.length).isNotEmpty;
    return PurchaseNoticeListener(
      child: Scaffold(
        appBar: AppBar(title: Text(l.textTitle)),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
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
              decoration: InputDecoration(labelText: l.textLine2, border: const OutlineInputBorder()),
              onChanged: (_) => setState(() {}),
            ),
            if (r.unsupported.isNotEmpty) NoticeBox(text: l.unsupportedChars(r.unsupported.join(' ')), warning: true),
            const SizedBox(height: 12),
            Text(l.textSize, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 6),
            SegmentedButton<int>(
              segments: [
                ButtonSegment(value: 1, label: Text(l.textSizeSmall)),
                ButtonSegment(value: 2, label: Text(l.textSizeLarge)),
              ],
              selected: {_scale},
              onSelectionChanged: (s) => setState(() => _scale = s.first),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: ColorBox(rgb: _text!.rgb),
              title: Text(l.textColor),
              subtitle: Text('${demoLabel(_text!)} · ${context.threadName(_text!)}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                final t = await pickThread(context, app, current: _text);
                if (t != null) setState(() => _text = t);
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: _bg == null ? const Icon(Icons.crop_square) : ColorBox(rgb: _bg!.rgb),
              title: Text(l.background),
              subtitle: Text(_bg == null ? l.backgroundEmpty : '${demoLabel(_bg!)} · ${context.threadName(_bg!)}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_bg != null) IconButton(tooltip: l.backgroundEmpty, onPressed: () => setState(() => _bg = null), icon: const Icon(Icons.close)),
                  const Icon(Icons.chevron_right),
                ],
              ),
              onTap: () async {
                final t = await pickThread(context, app, current: _bg);
                if (t != null) setState(() => _bg = t);
              },
            ),
            SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(l.frame), value: _border, onChanged: (v) => setState(() => _border = v)),
            const SizedBox(height: 12),
            if (grid != null) ...[
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: GridPreview(grid: grid, colors: [for (final t in r.palette) t.rgb]),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                [l.sizeLabel(grid.width, grid.height), l.colorsLabel(r.palette.length), if (needsPro) l.proPreview].join(' · '),
                textAlign: TextAlign.center,
              ),
            ],
            if (r.palette.any((t) => t.isDemo)) ...[const SizedBox(height: 8), NoticeBox(text: l.demoNotice)],
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: FilledButton.icon(
              onPressed: (grid == null || r.unsupported.isNotEmpty || _saving) ? null : () => _create(r),
              icon: const Icon(Icons.check),
              label: Text(l.createPattern),
            ),
          ),
        ),
      ),
    );
  }
}
