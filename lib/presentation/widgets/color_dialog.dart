import 'package:material_ui/material_ui.dart';

import '../../app/scope.dart';
import '../../domain/csv_import.dart' show parseHexColor;
import 'common.dart';

/// İplik rengini sorar (0xRRGGBB); vazgeçilirse null döner.
Future<int?> askColor(BuildContext context, {required String title, int? initial}) => showDialog<int>(
  context: context,
  builder: (_) => _ColorDialog(title: title, initial: initial),
);

String _hex(int rgb) => '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';

class _ColorDialog extends StatefulWidget {
  const _ColorDialog({required this.title, required this.initial});
  final String title;
  final int? initial;

  @override
  State<_ColorDialog> createState() => _ColorDialogState();
}

class _ColorDialogState extends State<_ColorDialog> {
  // Başlangıç rengi yoksa kutu boştur: kimse seçmediği bir rengi yanlışlıkla kaydetmesin.
  late final _text = TextEditingController(text: widget.initial == null ? '' : _hex(widget.initial!));
  late HSLColor _hsl = widget.initial == null ? const HSLColor.fromAHSL(1, 0, 0.6, 0.5) : HSLColor.fromColor(Color(0xFF000000 | widget.initial!));

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _slide(HSLColor c) => setState(() {
    _hsl = c;
    _text.text = _hex(c.toColor().toARGB32() & 0xFFFFFF);
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final rgb = parseHexColor(_text.text);
    void save() => Navigator.pop(context, rgb);
    return AlertDialog(
      scrollable: true,
      title: Text(widget.title),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 56,
              decoration: BoxDecoration(
                color: rgb == null ? null : Color(0xFF000000 | rgb),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Theme.of(context).colorScheme.outline),
              ),
              alignment: Alignment.center,
              child: rgb == null ? const Icon(Icons.palette_outlined) : null,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _text,
              autocorrect: false,
              enableSuggestions: false,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(labelText: l.colorHex, border: const OutlineInputBorder()),
              onChanged: (v) => setState(() {
                if (parseHexColor(v) case final rgb?) _hsl = HSLColor.fromColor(Color(0xFF000000 | rgb));
              }),
              onSubmitted: rgb == null ? null : (_) => save(),
            ),
            const SizedBox(height: 12),
            LabeledSlider(label: l.colorHue, value: _hsl.hue.roundToDouble(), min: 0, max: 360, divisions: 360, onChanged: (v) => _slide(_hsl.withHue(v))),
            for (final (label, value, set) in [
              (l.adjustSaturation, _hsl.saturation, _hsl.withSaturation),
              (l.colorLightness, _hsl.lightness, _hsl.withLightness),
            ])
              LabeledSlider(label: label, value: (value * 100).roundToDouble(), min: 0, max: 100, divisions: 100, onChanged: (v) => _slide(set(v / 100))),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(onPressed: rgb == null ? null : save, child: Text(l.save)),
      ],
    );
  }
}
