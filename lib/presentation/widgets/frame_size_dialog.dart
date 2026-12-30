import 'package:material_ui/material_ui.dart';

import '../../app/scope.dart';
import '../../domain/fabric.dart';
import '../../domain/frame_size.dart';
import 'common.dart';

/// Yaygın çerçeve ölçüleri, dikey yazılı.
const _presetsCm = <(double, double)>[(10, 15), (13, 18), (15, 20), (18, 24), (20, 30), (21, 29.7), (30, 40), (40, 50)];
const _presetsInch = <(double, double)>[(4, 6), (5, 7), (6, 8), (8, 10), (9, 12), (11, 14), (12, 16), (16, 20)];

/// Çerçevenin iç ölçüsünü sorar; vazgeçilirse null döner.
/// [landscape]: hazır ölçüler fotoğrafın yönünde önerilir.
Future<FrameSize?> showFrameSizeDialog(BuildContext context, {FrameSize? initial, required bool landscape}) => showDialog<FrameSize>(
  context: context,
  builder: (_) => _FrameSizeDialog(initial: initial, landscape: landscape),
);

class _FrameSizeDialog extends StatefulWidget {
  const _FrameSizeDialog({required this.initial, required this.landscape});
  final FrameSize? initial;
  final bool landscape;

  @override
  State<_FrameSizeDialog> createState() => _FrameSizeDialogState();
}

class _FrameSizeDialogState extends State<_FrameSizeDialog> {
  final _w = TextEditingController(), _h = TextEditingController();
  bool _filled = false;
  late LengthUnit _unit;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _unit = AppScope.of(context).unit;
    if (_filled) return;
    _filled = true;
    final f = widget.initial;
    if (f != null) _fill(FabricCalc.toUnit(f.widthCm, _unit), FabricCalc.toUnit(f.heightCm, _unit));
  }

  @override
  void dispose() {
    _w.dispose();
    _h.dispose();
    super.dispose();
  }

  void _fill(double w, double h) {
    _w.text = fmtInput(context, w);
    _h.text = fmtInput(context, h);
  }

  /// Kutudaki değer cm olarak; sayı değilse null.
  double? _cm(TextEditingController c) {
    final v = double.tryParse(c.text.trim().replaceAll(',', '.'));
    if (v == null || !v.isFinite) return null;
    return _unit == LengthUnit.cm ? v : v * kCmPerInch;
  }

  /// Boş kutu henüz hata değildir.
  String? _error(TextEditingController c, double? cm, (double, double) range) {
    if (c.text.trim().isEmpty || (cm != null && FrameSize.within(cm, range))) return null;
    final lo = (FabricCalc.toUnit(range.$1, _unit) * 10 - 1e-6).ceil() / 10, hi = (FabricCalc.toUnit(range.$2, _unit) * 10 + 1e-6).floor() / 10;
    return context.l.sizeRange(fmtInput(context, lo), fmtInput(context, hi), unitLabel(context.l, _unit));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final ul = unitLabel(l, _unit);
    final w = _cm(_w), h = _cm(_h);
    final wOk = w != null && FrameSize.within(w, FrameSize.range());
    final size = w == null || h == null ? null : FrameSize(w, h);
    final ok = size != null && size.valid;
    void submit() => Navigator.pop(context, size);
    Widget field(TextEditingController c, String label, String? error, {required bool last}) => TextField(
      controller: c,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: last ? TextInputAction.done : TextInputAction.next,
      decoration: InputDecoration(labelText: label, errorText: error, errorMaxLines: 6, border: const OutlineInputBorder()),
      onChanged: (_) => setState(() {}),
      onSubmitted: last && ok ? (_) => submit() : null,
    );
    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.all(24),
      title: Align(alignment: AlignmentDirectional.centerStart, child: OneLineLabel(l.frameSize)),
      content: SizedBox(
        width: 400, // tablette satırlar uzamasın; dar ekranda pencereye uyar
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.frameSizeHint),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final (a, b) in _unit == LengthUnit.cm ? _presetsCm : _presetsInch) _preset(widget.landscape ? (b, a) : (a, b), a4: a == 21 && b == 29.7),
              ],
            ),
            const SizedBox(height: 16),
            field(_w, l.physicalWidth(ul), _error(_w, w, FrameSize.range()), last: false),
            const SizedBox(height: 12),
            field(_h, l.physicalHeight(ul), _error(_h, h, FrameSize.range(wOk ? w : null)), last: true),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: _w.text.isEmpty && _h.text.isEmpty
                    ? null
                    : () => setState(() {
                        final t = _w.text;
                        _w.text = _h.text;
                        _h.text = t;
                      }),
                icon: const Icon(Icons.screen_rotation_alt),
                label: Text(l.swapSides),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(onPressed: ok ? submit : null, child: Text(l.apply)),
      ],
    );
  }

  Widget _preset((double, double) p, {required bool a4}) {
    final (w, h) = p;
    final ws = fmtInput(context, w), hs = fmtInput(context, h);
    return ChoiceChip(
      label: Text('$ws × $hs${a4 ? ' (A4)' : ''}'),
      showCheckmark: false,
      selected: _w.text == ws && _h.text == hs,
      onSelected: (_) => setState(() => _fill(w, h)),
    );
  }
}
