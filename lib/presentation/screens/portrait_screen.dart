import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../app/scope.dart';
import '../../domain/portrait.dart';
import '../../domain/thread.dart';
import '../../pattern_engine/pixel_font.dart';
import '../../pattern_engine/thread_match.dart';
import '../../renderer/pattern_view.dart' show kFabricLight;
import '../widgets/common.dart';
import '../widgets/portrait_paint.dart';
import 'project_screen.dart' show pickThread;

/// Ekranın sonucu; [template] null ise şablon kaldırılmıştır. Geri tuşu sonuç döndürmez.
typedef PortraitChoice = ({PortraitTemplate? template});

/// Portre şablonu: biçim, ad ve tarih, süs, çizgi ve renk. Fotoğrafın yeri kırpma ekranında ayarlanır.
class PortraitScreen extends StatefulWidget {
  const PortraitScreen({super.key, this.initial, this.image, this.aspect, this.ground, this.textOnly = false});
  final PortraitTemplate? initial;
  final ui.Image? image;

  /// Kadrajın oranı; seçilmemişse şablona yakışan oran.
  final double? aspect;

  /// Biçimin dışında kalan yerin rengi; null ise kumaş.
  final int? ground;

  /// Kadraj belli olduktan sonra: biçim ve yazıya ayrılan yer değişmez, yalnız yazı, süs ve renk değişir.
  final bool textOnly;

  @override
  State<PortraitScreen> createState() => _PortraitScreenState();
}

class _PortraitScreenState extends State<PortraitScreen> {
  late var _t = widget.initial ?? const PortraitTemplate();
  late final _name = TextEditingController(text: _t.name);
  late final _date = TextEditingController(text: _t.date);
  PortraitOverlay? _overlay;

  @override
  void dispose() {
    _name.dispose();
    _date.dispose();
    super.dispose();
  }

  PortraitTemplate get _template => PortraitTemplate(
    shape: _t.shape,
    name: _name.text.trim(),
    date: _date.text.trim(),
    motif: _t.motif,
    outline: _t.outline,
    ink: _t.ink,
    bandLines: widget.textOnly ? _t.effectiveBandLines : null,
  );

  PortraitOverlay _overlayFor(PortraitTemplate t) {
    final aspect = widget.aspect ?? t.suggestedAspect;
    final old = _overlay;
    if (old != null && old.template == t && old.aspect == aspect) return old;
    return _overlay = PortraitOverlay(t, aspect);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = AppScope.of(context);
    final t = _template;
    final bad = {for (final s in t.lines) ...unsupportedChars(s)};
    final ground = widget.ground;
    final preview = Padding(
      padding: const EdgeInsets.all(12),
      child: Semantics(
        image: true,
        label: [l.portraitActive(portraitShapeName(l, t.shape)), ...t.lines].join('. '),
        child: PortraitPreview(overlay: _overlayFor(t), image: widget.image, ground: ground == null ? kFabricLight : Color(0xFF000000 | ground)),
      ),
    );
    final options = SingleChildScrollView(padding: const EdgeInsets.all(16), child: _options(app.colorThreads, t, bad));
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.textOnly ? l.portraitEditText : l.portraitTitle),
        actions: [
          if (widget.initial != null && !widget.textOnly)
            IconButton(
              tooltip: l.portraitRemove,
              icon: const Icon(Icons.delete_outline),
              onPressed: () => Navigator.of(context).pop<PortraitChoice>((template: null)),
            ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, c) => isWide(context)
              ? Row(
                  children: [
                    SizedBox(width: 360, child: options),
                    const VerticalDivider(width: 1),
                    Expanded(child: preview),
                  ],
                )
              : Column(
                  children: [
                    // Yazarken klavye açıkken de sonuç görünür kalır.
                    SizedBox(height: c.maxHeight * 0.4, width: double.infinity, child: preview),
                    const Divider(height: 1),
                    Expanded(child: options),
                  ],
                ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton.icon(
            onPressed: bad.isNotEmpty
                ? null
                : () {
                    final now = _template;
                    Navigator.of(context).pop<PortraitChoice>((template: now.isPlain ? null : now));
                  },
            icon: const Icon(Icons.check),
            label: Text(l.apply),
          ),
        ),
      ),
    );
  }

  Widget _options(List<ThreadColor> threads, PortraitTemplate t, Set<String> bad) {
    final l = context.l;
    final small = Theme.of(context).textTheme.bodySmall;
    final ink = nearestThread(threads, t.ink);

    Widget choices<T>(String label, Iterable<(T, String, Widget?)> items, T selected, ValueChanged<T> onSelected) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final (value, text, icon) in items)
                ChoiceChip(
                  avatar: icon,
                  showCheckmark: icon == null,
                  label: Text(text, softWrap: true, maxLines: 3),
                  selected: value == selected,
                  onSelected: (_) => setState(() => onSelected(value)),
                ),
            ],
          ),
        ],
      ),
    );

    TextField field(TextEditingController c, String label) => TextField(
      controller: c,
      maxLength: PortraitTemplate.maxTextLength,
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      onChanged: (_) => setState(() {}),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!widget.textOnly) ...[
          Text(l.portraitHint, style: small),
          const SizedBox(height: 12),
          choices(
            l.portraitShape,
            [
              for (final s in const [PortraitShape.oval, PortraitShape.circle, PortraitShape.heart, PortraitShape.arch, PortraitShape.full])
                (s, portraitShapeName(l, s), PortraitShapeIcon(s)),
            ],
            _t.shape,
            (v) => _t = _t.copyWith(shape: v),
          ),
        ],
        field(_name, l.portraitName),
        const SizedBox(height: 4),
        field(_date, l.portraitDate),
        if (bad.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: NoticeBox(text: l.unsupportedChars(bad.join(' ')), warning: true),
          ),
        choices(
          l.portraitMotif,
          [
            (PortraitMotif.none, l.portraitMotifNone, null),
            (PortraitMotif.heart, l.portraitHeart, null),
            (PortraitMotif.paw, l.portraitPaw, null),
            (PortraitMotif.flower, l.portraitFlower, null),
            (PortraitMotif.star, l.portraitStar, null),
          ],
          _t.motif,
          (v) => _t = _t.copyWith(motif: v),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l.portraitOutline),
          value: _t.outline,
          onChanged: (v) => setState(() => _t = _t.copyWith(outline: v)),
        ),
        if (t.usesInk)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: ColorBox(rgb: ink.rgb),
            title: Text(l.portraitInk),
            subtitle: Text('${demoLabel(ink)} · ${context.threadName(ink)}\n${l.portraitInkHint}'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final picked = await pickThread(context, AppScope.read(context), current: ink);
              if (picked != null && mounted) setState(() => _t = _t.copyWith(ink: picked.rgb));
            },
          ),
      ],
    );
  }
}
