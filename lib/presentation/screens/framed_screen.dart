import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../adapters/file_adapter.dart';
import '../../app/project_controller.dart';
import '../../app/scope.dart';
import '../../domain/fabric.dart';
import '../../domain/frame_size.dart';
import '../../domain/framing.dart';
import '../../renderer/pattern_view.dart';
import '../widgets/common.dart';

/// Bitmiş işin çerçevede ve duvarda görünümü (şartname §13 E22).
class FramedScreen extends StatefulWidget {
  const FramedScreen({super.key, required this.controller, this.darkFabric = false});
  final ProjectController controller;

  /// Açılıştaki kumaş; önizlemede seçilen neyse o.
  final bool darkFabric;

  static Future<void> open(BuildContext context, ProjectController c, {bool darkFabric = false}) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => FramedScreen(controller: c, darkFabric: darkFabric),
    ),
  );

  @override
  State<FramedScreen> createState() => _FramedScreenState();
}

class _FramedScreenState extends State<FramedScreen> {
  // Ekran döner veya genişlerse görüntü yer değiştirir; hazır resim korunur.
  final GlobalKey _picture = GlobalKey();
  late final PatternPaintData _data;
  late final double _patternW, _patternH;
  bool _onWall = false;
  bool _mat = true;
  late bool _darkFabric = widget.darkFabric;
  FrameStyle _style = FrameStyle.lightWood;
  WallColor _wall = WallColor.light;

  /// Çerçevenin iç ölçüsü; null ise desene göre.
  FrameSize? _size;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final rev = widget.controller.rev, g = rev.grid;
    _data = PatternPaintData(grid: g, colors: [for (final p in rev.palette) p.thread.rgb], symbols: const [], gridVersion: widget.controller.version);
    _patternW = FabricCalc.finishedCm(g.width, rev.settings.count);
    _patternH = FabricCalc.finishedCm(g.height, rev.settings.count);
    if (_fits(rev.settings.frame)) _size = rev.settings.frame;
  }

  bool _fits(FrameSize? f) => f != null && Framing.of(patternW: _patternW, patternH: _patternH, frame: f) != null;

  FramedLook get _look => FramedLook(
    framing: Framing.of(patternW: _patternW, patternH: _patternH, frame: _size, mat: _mat)!,
    style: _style,
    wall: _wall,
    onWall: _onWall,
    darkFabric: _darkFabric,
  );

  Future<void> _export({required bool share}) async {
    final files = AppScope.read(context).files;
    final l = context.l;
    setState(() => _busy = true);
    try {
      final png = await renderFramedPng(_data, _look);
      final name = '${safeFileName(widget.controller.project.name)}.png';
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
    final l = context.l, unit = AppScope.of(context).unit, ul = unitLabel(l, unit);
    final small = Theme.of(context).textTheme.bodySmall;
    final look = _look, f = look.framing;
    final own = widget.controller.rev.settings.frame;
    final sizes = {if (_fits(own)) own!, ...FrameSize.readyFor(_patternW, _patternH, unit)};
    final matFits = Framing.matFits(patternW: _patternW, patternH: _patternH, frame: _size);
    String cm(double w, double h) =>
        '${fmtInput(context, FabricCalc.toUnit(w, unit), decimals: 1)} × ${fmtInput(context, FabricCalc.toUnit(h, unit), decimals: 1)} $ul';
    final outer = l.framedOuter(cm(f.outerW, f.outerH));
    final wide = isWide(context);
    final picture = FramedPicture(key: _picture, data: _data, look: look, label: '${l.framedTitle}. $outer');

    Widget choices<T>(String label, Iterable<(T, String)> items, T selected, ValueChanged<T> onSelected) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final (value, text) in items)
                ChoiceChip(
                  // Büyük yazıda sığmayan seçenek kesilmez, alt satıra iner.
                  label: Text(text, softWrap: true, maxLines: 3),
                  selected: value == selected,
                  onSelected: (_) => setState(() => onSelected(value)),
                ),
            ],
          ),
        ],
      ),
    );

    final options = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        choices(l.framedView, [(false, l.framedClose), (true, l.framedWall)], _onWall, (v) => _onWall = v),
        if (look.onWall)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              look.onShelf
                  ? l.framedMugScale('${fmtInput(context, FabricCalc.toUnit(FramedLook.mugCm, unit), decimals: 0)} $ul')
                  : l.framedSofaScale('${fmtInput(context, FabricCalc.toUnit(FramedLook.sofaCm, unit), decimals: 0)} $ul'),
              style: small,
            ),
          ),
        choices<FrameSize?>(l.frameSize, [(null, l.framedAuto), for (final s in sizes) (s, cm(s.widthCm, s.heightCm))], _size, (v) => _size = v),
        Text('${l.framedInner(cm(f.openingW, f.openingH))}\n$outer', style: small),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l.framedMat),
          subtitle: matFits ? null : Text(l.framedNoMat),
          value: _mat && matFits,
          onChanged: matFits ? (v) => setState(() => _mat = v) : null,
        ),
        choices(
          l.frame,
          [
            (FrameStyle.lightWood, l.framedLightWood),
            (FrameStyle.darkWood, l.framedDarkWood),
            (FrameStyle.black, l.framedBlack),
            (FrameStyle.white, l.framedWhite),
          ],
          _style,
          (v) => _style = v,
        ),
        choices(
          l.framedWallColor,
          [(WallColor.light, l.framedWallLight), (WallColor.green, l.framedWallGreen), (WallColor.dark, l.framedWallDark)],
          _wall,
          (v) => _wall = v,
        ),
        choices(l.framedFabric, [(false, l.fabricLight), (true, l.fabricDark)], _darkFabric, (v) => _darkFabric = v),
        const SizedBox(height: 4),
        // Tarayıcıda paylaşım indirmeye düşer; aynı işi yapan iki düğme gösterilmez.
        if (!kIsWeb) ...[
          FilledButton.icon(onPressed: _busy ? null : () => _export(share: true), icon: const Icon(Icons.ios_share), label: Text(l.share)),
          const SizedBox(height: 8),
        ],
        OutlinedButton.icon(onPressed: _busy ? null : () => _export(share: false), icon: const Icon(Icons.save_alt), label: Text(l.saveToDevice)),
        const SizedBox(height: 12),
        Text(l.framedHint, style: small),
      ],
    );
    return Scaffold(
      appBar: AppBar(title: Text(l.framedTitle)),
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
                    child: Padding(padding: const EdgeInsets.all(16), child: picture),
                  ),
                ],
              )
            : Column(
                children: [
                  // Görüntü yerinde durur: seçenek değişince sonuç kaydırmadan görülür.
                  SizedBox(
                    height: MediaQuery.sizeOf(context).height * 0.42,
                    child: Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 8), child: picture),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: SingleChildScrollView(padding: const EdgeInsets.all(16), child: options),
                  ),
                ],
              ),
      ),
    );
  }
}

/// [look]'un resmi. Yenisi hazır olana kadar eskisi durur.
class FramedPicture extends StatefulWidget {
  const FramedPicture({super.key, required this.data, required this.look, required this.label});
  final PatternPaintData data;
  final FramedLook look;
  final String label;

  @override
  State<FramedPicture> createState() => _FramedPictureState();
}

class _FramedPictureState extends State<FramedPicture> {
  ui.Image? _image;
  FramedLook? _wanted;

  @override
  void initState() {
    super.initState();
    _render();
  }

  @override
  void didUpdateWidget(covariant FramedPicture old) {
    super.didUpdateWidget(old);
    if (widget.look != _wanted) _render();
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  Future<void> _render() async {
    final look = _wanted = widget.look;
    final ui.Image image;
    try {
      image = await renderFramed(widget.data, look, longSide: 1400);
    } catch (_) {
      return; // Eski resim durur; kaydedip paylaşırken asıl hata bildirilir.
    }
    if (!mounted || look != _wanted) return image.dispose();
    setState(() {
      _image?.dispose();
      _image = image;
    });
  }

  @override
  Widget build(BuildContext context) => Center(
    child: Semantics(
      image: true,
      label: widget.label,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: RawImage(image: _image, fit: BoxFit.contain, filterQuality: FilterQuality.medium),
      ),
    ),
  );
}
