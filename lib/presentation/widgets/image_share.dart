import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../adapters/file_adapter.dart';
import '../../app/project_controller.dart';
import '../../app/scope.dart';
import '../../renderer/pattern_view.dart';
import '../screens/framed_screen.dart';
import 'common.dart';

/// Deseni PNG olarak paylaşma: işlenmiş görünüm, kasnakta veya şu ana kadar işlenen kısım.
class ImageShareSection extends StatefulWidget {
  const ImageShareSection({super.key, required this.controller});
  final ProjectController controller;

  @override
  State<ImageShareSection> createState() => _ImageShareSectionState();
}

class _ImageShareSectionState extends State<ImageShareSection> {
  late PatternImageKind _kind;
  Uint8List? _preview;
  Object? _previewKey;
  bool _busy = false;

  ProjectController get c => widget.controller;

  @override
  void initState() {
    super.initState();
    final p = c.progress;
    _kind = p.done > 0 && !p.complete ? PatternImageKind.progress : PatternImageKind.stitched;
    _refresh();
  }

  @override
  void didUpdateWidget(covariant ImageShareSection old) {
    super.didUpdateWidget(old);
    _refresh();
  }

  PatternPaintData get _data => PatternPaintData(
    grid: c.rev.grid,
    colors: [for (final p in c.rev.palette) p.thread.rgb],
    symbols: const [],
    gridVersion: c.version,
    progress: c.rev.progress,
  );

  Future<void> _refresh() async {
    final key = (c.rev.id, c.version, c.marksVersion, _kind);
    if (key == _previewKey) return;
    _previewKey = key;
    try {
      final png = await renderPatternImage(_data, _kind, longSide: 720);
      if (mounted && _previewKey == key) setState(() => _preview = png);
    } catch (_) {
      // Önizleme yoksa düğmeler yine çalışır; asıl hata orada gösterilir.
    }
  }

  Future<void> _export({required bool share}) async {
    final files = AppScope.read(context).files;
    final l = context.l;
    setState(() => _busy = true);
    try {
      final png = await renderPatternImage(_data, _kind);
      final name = '${safeFileName(c.project.name)}.png';
      if (share) {
        await files.share(png, name, 'image/png');
      } else if (await files.save(png, name, 'image/png') && mounted) {
        showSnack(context, l.imageSaved);
      }
    } catch (e) {
      if (mounted) showSnack(context, l.errorGeneric('$e'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final kinds = [(PatternImageKind.stitched, l.viewFabric), (PatternImageKind.hoop, l.viewHoop), (PatternImageKind.progress, l.imageProgress)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.imageTitle, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(l.imageHint, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final (kind, label) in kinds)
              ChoiceChip(
                label: Text(label),
                selected: _kind == kind,
                onSelected: (_) {
                  setState(() => _kind = kind);
                  _refresh();
                },
              ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 200,
          child: _preview == null
              ? null
              : Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.memory(_preview!, gaplessPlayback: true, filterQuality: FilterQuality.medium, semanticLabel: l.imageTitle),
                  ),
                ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            // Tarayıcıda paylaşım indirmeye düşer; aynı işi yapan iki düğme gösterilmez.
            if (!kIsWeb) FilledButton.icon(onPressed: _busy ? null : () => _export(share: true), icon: const Icon(Icons.ios_share), label: Text(l.share)),
            OutlinedButton.icon(onPressed: _busy ? null : () => _export(share: false), icon: const Icon(Icons.save_alt), label: Text(l.saveToDevice)),
            OutlinedButton.icon(onPressed: () => FramedScreen.open(context, c), icon: const Icon(Icons.filter_frames_outlined), label: Text(l.framedTitle)),
          ],
        ),
      ],
    );
  }
}
