import 'dart:async';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../adapters/engine/engine_runner.dart';
import '../../app/project_controller.dart';
import '../../app/scope.dart';
import '../../catalog/demo_catalog.dart';
import '../../domain/access.dart';
import '../../domain/focus_region.dart';
import '../../domain/fabric.dart';
import '../../domain/frame_size.dart';
import '../../domain/inventory.dart';
import '../../domain/portrait.dart';
import '../../domain/project.dart';
import '../../domain/thread.dart';
import '../../domain/thread_estimate.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../pattern_engine/engine.dart';
import '../../pattern_engine/image_input.dart';
import '../../pattern_engine/portrait.dart';
import '../widgets/common.dart';
import '../widgets/grid_preview.dart';
import '../widgets/paywall.dart';
import '../widgets/portrait_paint.dart';
import 'inventory_screen.dart';
import 'portrait_screen.dart';
import 'project_screen.dart';

enum SizeMode { stitches, physical }

/// Çok satırlı etikette simge yeri yazının yüksekliği kadar genişlemesin.
const _chipIcon = BoxConstraints(maxWidth: 24, maxHeight: 24);

/// Kumaş, boyut ve palet seçeneklerini karşılaştırma. Mevcut projede "boyut/renk değiştir" için de kullanılır.
class SetupScreen extends StatefulWidget {
  const SetupScreen({
    super.key,
    required this.source,
    required this.encodedSource,
    required this.crop,
    required this.transparentMode,
    required this.backgroundRgb,
    required this.suggestedName,
    this.fullSource,
    this.existing,
    this.initial,
    this.focus,
    this.portrait,
    this.frame,
    this.fitToFrame = false,
    this.recropped = false,
  });

  final RgbaImage source;
  final Uint8List encodedSource;
  final Uint8List? fullSource;
  final CropSpec? crop;
  final TransparentMode transparentMode;
  final int backgroundRgb;
  final String suggestedName;

  /// Verilirse sonuç bu projeye yeni revizyon olarak uygulanır.
  final ProjectController? existing;
  final GenerationSettings? initial;

  /// Kırpma ekranında seçilen odak bölgesi (temizlemeden korunur; Pro, ücretsizde önizleme).
  final FocusRegion? focus;

  /// Kırpma ekranında seçilen portre şablonu; burada yalnız yazısı değişebilir.
  final PortraitTemplate? portrait;

  /// Kırpma ekranında yazılan çerçeve ölçüsü; projeyle saklanır.
  final FrameSize? frame;

  /// Desen boyutu [frame] ölçüsüne göre kurulur (kırpma ekranından gelince). Değilse projenin boyutu korunur.
  final bool fitToFrame;

  /// Mevcut projenin kadrajı değişti: [source] yeni kadrajdır ve sonuçla birlikte saklanır.
  final bool recropped;

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  late double _count;
  bool _customCount = false;
  SizeMode _sizeMode = SizeMode.stitches;
  late int _width;
  double _physical = 15;
  bool _noExceed = false;

  /// "Bu ölçüyü aşma" açıkken isteğe bağlı yükseklik sınırı (seçili birimde).
  double? _maxHeight;

  /// En küçük desen bile sınıra sığmıyor: sessizce aşmak yerine söylenir.
  bool _limitTooSmall = false;
  late double _marginCm;
  late int _colors;
  bool _advancedColors = false;
  late CleanupLevel _cleanup;
  late int _newLimit;
  late PaletteMode _selected;
  late final TextEditingController _name;
  late final TextEditingController _countCtl;
  final _physCtl = TextEditingController();
  final _maxHeightCtl = TextEditingController();

  EngineJob<OptionsResult>? _job;
  OptionsResult? _results;

  /// Görünen sonucun üretildiği ayarlar. Ayar değişip üretim iptal edilirse sonuç eskir ve
  /// kaydedilemez; aksi halde eski desen yeni ayarlarla (ve yanlış sınırla) saklanırdı.
  Object? _resultsFor;
  bool _started = false;
  (EngineStage, double)? _progress;
  Object? _error;
  Timer? _debounce;
  bool _saving = false;
  FocusRegion? _focus;
  PortraitTemplate? _portrait;
  late PhotoAdjust _adjust;

  Object get _inputs => (_width, _height, _colors, _cleanup, _newLimit, _focus, _portrait, _adjust, AppScope.read(context).ownColors);
  bool get _stale => _results == null || _resultsFor != _inputs;

  int get _maxWidth {
    final maxAxis = AccessLimits.pro.maxAxis;
    return _aspect >= 1 ? maxAxis : (maxAxis * _aspect).floor().clamp(1, maxAxis);
  }

  /// Çok dar görselde (panorama) üst sınır 10'un altına inebilir.
  int get _minWidth => _maxWidth < 10 ? _maxWidth : 10;

  double get _aspect => widget.source.width / widget.source.height;
  int get _height => otherAxis(_width, _aspect);

  @override
  void initState() {
    super.initState();
    final i = widget.initial;
    _count = i?.count ?? 14;
    _customCount = !kStandardCounts.contains(_count);
    _width = i?.cols ?? (_aspect >= 1 ? 60 : otherAxis(60, 1 / _aspect));
    _width = _width.clamp(_minWidth, _maxWidth);
    _marginCm = i?.marginCm ?? 5;
    _colors = i?.maxColors ?? 12;
    _advancedColors = _colors > 50;
    _cleanup = i?.cleanup ?? CleanupLevel.balanced;
    _newLimit = i?.economicNewLimit ?? 5;
    _selected = i?.mode ?? PaletteMode.detailed;
    _adjust = i?.adjust ?? PhotoAdjust.none;
    // Kadraj değiştiyse eski odak bölgesi yeni kadraja taşınmaz; kırpma ekranındaki seçim geçerlidir.
    _focus = widget.recropped ? widget.focus : (widget.focus ?? i?.focus);
    _portrait = widget.recropped ? widget.portrait : (widget.portrait ?? i?.portrait);
    _name = TextEditingController(text: widget.suggestedName);
    _countCtl = TextEditingController(text: _count.toStringAsFixed(_count % 1 == 0 ? 0 : 1));
    _physical = FabricCalc.finishedCm(_width, _count);
    WidgetsBinding.instance.addPostFrameCallback((_) => _regenerate());
  }

  bool _frameApplied = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_frameApplied) return;
    _frameApplied = true;
    _applyFrame();
  }

  /// Çerçeve ölçüsü varsa boyut kendiliğinden dolar: genişlik ve en fazla yükseklik, "bu ölçüyü aşma" açık.
  void _applyFrame() {
    final f = widget.frame;
    if (f == null) return;
    final unit = AppScope.read(context).unit;
    final before = _width, physical = _physical;
    _noExceed = true;
    _physical = FabricCalc.toUnit(f.widthCm, unit);
    _maxHeight = FabricCalc.toUnit(f.heightCm, unit);
    _applyPhysical(unit);
    if (!widget.fitToFrame && _width != before) {
      // Boyut sonradan elle değiştirilmiş: açılışta kullanıcının boyutu değişmez.
      _width = before;
      _physical = physical;
      _maxHeight = null;
      _noExceed = _limitTooSmall = false;
      return;
    }
    _sizeMode = SizeMode.physical;
    _physCtl.text = fmtInput(context, _physical);
    _maxHeightCtl.text = fmtInput(context, _maxHeight!);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _job?.cancel();
    _name.dispose();
    _countCtl.dispose();
    _physCtl.dispose();
    _maxHeightCtl.dispose();
    super.dispose();
  }

  GenerationSettings get _settings => GenerationSettings(
    cols: _width,
    rows: _height,
    count: _count,
    marginCm: _marginCm,
    maxColors: _colors,
    mode: _selected,
    cleanup: _cleanup,
    economicNewLimit: _newLimit,
    transparentMode: widget.transparentMode,
    backgroundRgb: widget.backgroundRgb,
    crop: widget.crop,
    focus: _focus,
    portrait: _portrait,
    frame: widget.frame,
    adjust: _adjust,
    catalogVersion: AppScope.read(context).ownColors ? 'user-list' : kDemoCatalogInfo.version,
  );

  void _schedule() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), _regenerate);
  }

  /// [saveAfter] yalnız bu işin sonucu için geçerlidir ("ücretsiz sınıra indir ve devam et"). İş iptal edilir,
  /// hata verir veya yerini yeni bir iş alırsa kendiliğinden kayıt yapılmaz.
  void _regenerate({bool saveAfter = false}) {
    if (!mounted) return;
    final app = AppScope.read(context);
    _debounce?.cancel();
    _job?.cancel();
    final inputs = _inputs;
    final job = app.engine.generate(
      PatternRequest(
        image: widget.source,
        cols: _width,
        rows: _height,
        maxColors: _colors,
        catalog: app.colorThreads,
        modes: PaletteMode.values,
        ownedKeys: app.ownedKeys,
        extraOwned: app.extraOwnedThreads,
        economicNewLimit: _newLimit,
        cleanup: _cleanup,
        transparentMode: widget.transparentMode,
        backgroundRgb: widget.backgroundRgb,
        focus: _focus,
        portrait: _portrait,
        adjust: _adjust,
      ),
    );
    _job = job;
    setState(() {
      _started = true;
      _progress = job.progress.value;
      _error = null;
    });
    job.progress.addListener(() {
      if (mounted && _job == job) setState(() => _progress = job.progress.value);
    });
    job.result.then(
      (r) {
        // Eski sonuç yeni işi ezmez.
        if (!mounted || job.generation != app.engine.latestGeneration) return;
        setState(() {
          _results = r;
          _resultsFor = inputs;
          _progress = null;
        });
        if (saveAfter) _save();
      },
      onError: (Object e) {
        if (!mounted || job.generation != app.engine.latestGeneration || e is CancelledException) return;
        setState(() {
          _error = e;
          _progress = null;
        });
      },
    );
  }

  List<ProReason> _reasons(AccessLimits limits) => proReasonsFor(
    limits: limits,
    width: _width,
    height: _height,
    colors: _colors,
    alternativePalette: _selected != PaletteMode.detailed,
    advancedCleanup: _cleanup == CleanupLevel.easy,
    usesProtectMask: _focus != null,
  );

  void _fitToFree() {
    final fit = fitSettingsToLimits(width: _width, aspect: _aspect, colors: _colors, limits: AccessLimits.free);
    final unit = AppScope.read(context).unit;
    setState(() {
      _width = fit.width;
      _colors = fit.colors;
      _advancedColors = false;
      if (_selected != PaletteMode.detailed) _selected = PaletteMode.detailed;
      if (_cleanup == CleanupLevel.easy) _cleanup = CleanupLevel.balanced;
      _focus = null;
      _physical = FabricCalc.toUnit(FabricCalc.finishedCm(_width, _count), unit);
      _physCtl.text = fmtInput(context, _physical, decimals: 1);
    });
    // Şablonun yazısı küçülen desene sığmıyorsa eksik yazıyla kaydedilmez; ekranda nedeni yazar.
    _regenerate(saveAfter: _textFits);
  }

  bool get _textFits {
    final p = _portrait;
    return p == null || PortraitText(p).fits(_width, _height);
  }

  /// Ad veya tarih kırpmaya dönmeden düzeltilir; fotoğrafın yeri değişmez.
  Future<void> _editPortrait() async {
    final choice = await Navigator.of(context).push<PortraitChoice>(
      MaterialPageRoute(
        builder: (_) => PortraitScreen(
          initial: _portrait,
          aspect: _aspect,
          ground: widget.transparentMode == TransparentMode.fill ? widget.backgroundRgb : null,
          textOnly: true,
        ),
      ),
    );
    final t = choice?.template;
    if (t == null || t == _portrait || !mounted) return;
    setState(() => _portrait = t);
    _schedule();
  }

  Future<void> _save() async {
    final app = AppScope.read(context);
    final res = _results?[_selected];
    if (res == null || !res.ok || _stale || !_textFits) return;
    final reasons = _reasons(app.limits);
    final needsActive = widget.existing == null && !app.canCreateActiveProject;
    if (reasons.isNotEmpty || needsActive) {
      final candidate = needsActive ? app.activeProjects.where((p) => p.countsAsActive).firstOrNull : null;
      final choice = await showPaywall(
        context,
        reasons: [...reasons, if (needsActive) ProReason.activeProjects],
        offerFitToFree: reasons.any((r) => r != ProReason.activeProjects),
        archiveCandidate: reasons.isEmpty ? candidate : null,
      );
      if (!mounted) return;
      switch (choice) {
        case PaywallChoice.purchased:
          break;
        case PaywallChoice.fitToFree:
          _fitToFree();
          return;
        case PaywallChoice.archiveOther:
          if (candidate != null) await app.setStatus(candidate, ProjectStatus.archived);
        case PaywallChoice.dismissed:
          return; // çalışma korunur
      }
      if (!mounted) return;
      if (_reasons(app.limits).isNotEmpty || (widget.existing == null && !app.canCreateActiveProject)) return;
    }
    setState(() => _saving = true);
    try {
      final settings = _settings;
      if (widget.existing != null) {
        await widget.existing!.applyRegenerated(res, settings, newSource: widget.recropped ? widget.encodedSource : null);
        if (mounted) Navigator.of(context).pop(true);
        return;
      }
      final p = await app.createProject(
        name: _name.text.trim().isEmpty ? context.l.defaultProjectName : _name.text.trim(),
        kind: ProjectKind.photo,
        grid: res.grid,
        palette: res.palette,
        settings: settings,
        sourceRgb8: res.sourceRgb8,
        normalizedSource: widget.encodedSource,
        fullSource: widget.fullSource,
        protect: res.protect,
      );
      if (!mounted) return;
      await Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute<void>(builder: (_) => ProjectScreen(projectId: p.id)), (r) => r.isFirst);
    } catch (e) {
      if (mounted) showSnack(context, context.l.errorStorage);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  // ------------------------------------------------------------- arayüz

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final wide = isWide(context);
    final settings = _settingsPanel(l);
    final options = _optionsPanel(l);
    return PurchaseNoticeListener(
      child: Scaffold(
        appBar: AppBar(title: Text(widget.existing == null ? l.setupTitle : l.changeSizeOrColors)),
        body: SafeArea(
          child: wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 380,
                      child: ListView(padding: const EdgeInsets.all(16), children: [settings]),
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(
                      child: ListView(padding: const EdgeInsets.all(16), children: [options]),
                    ),
                  ],
                )
              : ListView(padding: const EdgeInsets.all(16), children: [options, const SizedBox(height: 16), settings]),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: FilledButton.icon(
              onPressed: (_saving || _stale || _results?[_selected]?.ok != true || _progress != null || !_textFits) ? null : _save,
              icon: _saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.check),
              label: Text(l.useThisOption),
            ),
          ),
        ),
      ),
    );
  }

  Widget _settingsPanel(AppLocalizations l) {
    final app = AppScope.of(context);
    final unit = app.unit;
    final ul = unitLabel(l, unit);
    final fabric = FabricCalc(columns: _width, rows: _height, count: _count, marginCm: _marginCm);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.existing == null) ...[
          TextField(
            controller: _name,
            decoration: InputDecoration(labelText: l.projectName, border: const OutlineInputBorder()),
          ),
          const SizedBox(height: 16),
        ],
        Text(l.fabricCount, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final c in kStandardCounts)
              ChoiceChip(
                label: Text(l.countValue(c.toInt())),
                selected: !_customCount && _count == c,
                onSelected: (_) => setState(() {
                  _customCount = false;
                  _count = c;
                  _onCountChanged();
                }),
              ),
            ChoiceChip(label: Text(l.countCustom), selected: _customCount, onSelected: (_) => setState(() => _customCount = true)),
          ],
        ),
        if (_customCount)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: TextField(
              controller: _countCtl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: l.fabricCount, suffixText: 'ct', border: const OutlineInputBorder()),
              onChanged: (v) {
                final c = double.tryParse(v.replaceAll(',', '.'));
                if (c != null && c >= 5 && c <= 40) {
                  setState(() {
                    _count = c;
                    _onCountChanged();
                  });
                }
              },
            ),
          ),
        const SizedBox(height: 16),
        SegmentedButton<SizeMode>(
          segments: [
            ButtonSegment(value: SizeMode.stitches, label: Text(l.sizeByStitches)),
            ButtonSegment(value: SizeMode.physical, label: Text(l.sizeByPhysical)),
          ],
          selected: {_sizeMode},
          onSelectionChanged: (s) => setState(() {
            _sizeMode = s.first;
            _physical = FabricCalc.toUnit(FabricCalc.finishedCm(_width, _count), unit);
            _physCtl.text = fmtInput(context, _physical, decimals: 1);
            // İlmek kipinde büyütülen desen, ekranda duran sınıra yeniden uydurulur.
            if (_sizeMode == SizeMode.physical && _noExceed) {
              final before = _width;
              _applyPhysical(unit);
              if (_width != before) _schedule();
            }
          }),
        ),
        const SizedBox(height: 8),
        if (_sizeMode == SizeMode.stitches)
          LabeledSlider(
            label: l.widthStitches,
            value: _width.toDouble(),
            min: _minWidth.toDouble(),
            max: _maxWidth.toDouble(),
            // Klavye ve ekran okuyucu adımı tek ilmek olsun (adımsız sürgüde aralığın %5'i kadar atlar).
            divisions: _maxWidth > _minWidth ? _maxWidth - _minWidth : null,
            display: '$_width × $_height',
            onChanged: (v) => setState(() => _width = v.round()),
            onChangeEnd: (_) => _schedule(),
          )
        else ...[
          TextField(
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: l.physicalWidth(ul), border: const OutlineInputBorder()),
            controller: _physCtl,
            // Sayı klavyesinde (iOS) "bitti" tuşu olmayabilir: yazdıkça uygulanır.
            onChanged: (v) {
              final x = double.tryParse(v.replaceAll(',', '.'));
              if (x == null || x <= 0) return;
              setState(() {
                _physical = x;
                _applyPhysical(unit);
              });
              _schedule();
            },
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: _noExceed,
            title: Text(l.noExceed),
            onChanged: (v) {
              setState(() {
                _noExceed = v ?? false;
                _applyPhysical(unit);
              });
              _schedule();
            },
          ),
          if (_noExceed)
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 8),
              child: TextField(
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: l.maxHeight(ul), helperText: l.maxHeightHint, helperMaxLines: 6, border: const OutlineInputBorder()),
                controller: _maxHeightCtl,
                onChanged: (v) {
                  final x = double.tryParse(v.replaceAll(',', '.'));
                  setState(() {
                    _maxHeight = x != null && x > 0 ? x : null;
                    _applyPhysical(unit);
                  });
                  _schedule();
                },
              ),
            ),
          if (_noExceed && _limitTooSmall) ...[
            NoticeBox(text: l.limitTooSmall(_minWidth), warning: true, icon: Icons.warning_amber_outlined),
            const SizedBox(height: 8),
          ],
          Text(l.actualSize(fmtLen(context, fabric.patternWidthCm, unit), fmtLen(context, fabric.patternHeightCm, unit), ul)),
          Text(l.sizeLabel(_width, _height), style: Theme.of(context).textTheme.bodySmall),
        ],
        const SizedBox(height: 12),
        LabeledSlider(
          label: l.margin(ul),
          value: FabricCalc.toUnit(_marginCm, unit),
          min: 0,
          max: unit == LengthUnit.cm ? 15 : 6,
          divisions: unit == LengthUnit.cm ? 30 : 24,
          display: fmtNum(context, FabricCalc.toUnit(_marginCm, unit), decimals: 1),
          onChanged: (v) => setState(() => _marginCm = unit == LengthUnit.cm ? v : v * kCmPerInch),
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                InfoRow(l.patternSizeLabel, '${fmtLen(context, fabric.patternWidthCm, unit)} × ${fmtLen(context, fabric.patternHeightCm, unit)} $ul'),
                InfoRow(l.fabricCutLabel, '${fmtLen(context, fabric.fabricWidthCm, unit)} × ${fmtLen(context, fabric.fabricHeightCm, unit)} $ul'),
                InfoRow(l.shoppingLabel, '${fabric.shoppingWidth(unit)} × ${fabric.shoppingHeight(unit)} $ul'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (app.userThreads.isNotEmpty) ...[
          Text(l.colorSource, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 6),
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: true, label: Text(l.colorSourceOwn(app.userThreads.length))),
              ButtonSegment(value: false, label: Text(l.colorSourceDemo)),
            ],
            selected: {app.ownColors},
            onSelectionChanged: (s) async {
              await app.setOwnColors(s.first);
              if (mounted) _schedule();
            },
          ),
          const SizedBox(height: 4),
          Text(app.ownColors ? l.colorSourceOwnHint : l.demoNotice, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 12),
        ],
        LabeledSlider(
          label: l.maxColors,
          value: _colors.toDouble(),
          min: 5,
          max: _advancedColors ? 120 : 50,
          divisions: _advancedColors ? 115 : 45,
          onChanged: (v) => setState(() => _colors = v.round()),
          onChangeEnd: (_) => _schedule(),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: _advancedColors,
          title: Text('${l.benefitColors} (Pro)'),
          onChanged: (v) => setState(() {
            _advancedColors = v;
            if (!v && _colors > 50) {
              _colors = 50;
              _schedule();
            }
          }),
        ),
        _adjustTile(l),
        const SizedBox(height: 4),
        Text(l.cleanup, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 6),
        SegmentedButton<CleanupLevel>(
          segments: [
            ButtonSegment(value: CleanupLevel.detailed, label: OneLineLabel(l.cleanupDetailed)),
            ButtonSegment(value: CleanupLevel.balanced, label: OneLineLabel(l.cleanupBalanced)),
            ButtonSegment(value: CleanupLevel.easy, label: OneLineLabel(l.cleanupEasy)),
          ],
          selected: {_cleanup},
          onSelectionChanged: (s) {
            setState(() => _cleanup = s.first);
            _schedule();
          },
        ),
        const SizedBox(height: 12),
        LabeledSlider(
          label: l.economicNewLimit,
          value: _newLimit.toDouble(),
          min: 0,
          max: 15,
          divisions: 15,
          onChanged: (v) => setState(() => _newLimit = v.round()),
          onChangeEnd: (_) => _schedule(),
        ),
      ],
    );
  }

  /// Parlaklık, karşıtlık, doygunluk: soluk ya da karanlık fotoğrafta renkler ayrışsın diye.
  Widget _adjustTile(AppLocalizations l) {
    Widget slider(String label, int value, PhotoAdjust Function(int) set) => LabeledSlider(
      label: label,
      value: value.toDouble(),
      min: -PhotoAdjust.limit.toDouble(),
      max: PhotoAdjust.limit.toDouble(),
      divisions: 2 * PhotoAdjust.limit,
      display: value > 0 ? '+$value' : '$value',
      onChanged: (v) => setState(() => _adjust = set(v.round())),
      onChangeEnd: (_) => _schedule(),
    );
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      initiallyExpanded: !_adjust.isNeutral,
      title: Text(l.photoAdjust),
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(l.adjustHint, style: Theme.of(context).textTheme.bodySmall),
        ),
        const SizedBox(height: 8),
        slider(l.adjustBrightness, _adjust.brightness, (v) => _adjust.copyWith(brightness: v)),
        slider(l.adjustContrast, _adjust.contrast, (v) => _adjust.copyWith(contrast: v)),
        slider(l.adjustSaturation, _adjust.saturation, (v) => _adjust.copyWith(saturation: v)),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton(
            onPressed: _adjust.isNeutral
                ? null
                : () {
                    setState(() => _adjust = PhotoAdjust.none);
                    _schedule();
                  },
            child: Text(l.resetAdjust),
          ),
        ),
      ],
    );
  }

  void _applyPhysical(LengthUnit unit) {
    int stitches(double length) => FabricCalc.stitchesForLength(length, unit, _count, noExceed: _noExceed);
    var w = stitches(_physical);
    final h = _noExceed ? _maxHeight : null;
    if (h != null) w = FabricCalc.widthWithin(maxCols: w, maxRows: stitches(h), aspect: _aspect);
    _width = w.clamp(_minWidth, _maxWidth);
    _limitTooSmall = w < _width;
  }

  void _onCountChanged() {
    if (_sizeMode == SizeMode.physical) {
      _applyPhysical(AppScope.read(context).unit);
      _schedule();
    }
  }

  Widget _optionsPanel(AppLocalizations l) {
    final app = AppScope.of(context);
    final res = _results;
    final reasons = _reasons(app.limits);
    final children = <Widget>[
      // Büyük yazıda etiket alt satıra iner.
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        children: [
          Text(l.optionsTitle, style: Theme.of(context).textTheme.titleMedium),
          if (reasons.isNotEmpty)
            Chip(avatar: const Icon(Icons.star_outline, size: 16), avatarBoxConstraints: _chipIcon, label: Text(l.proPreview, softWrap: true, maxLines: 3)),
        ],
      ),
      const SizedBox(height: 8),
      if (_focus != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: InputChip(
              avatar: const Icon(Icons.center_focus_strong, size: 18),
              label: Text(app.limits.protectMask ? l.focusActive : '${l.focusActive} · Pro'),
              deleteButtonTooltipMessage: l.focusRemove,
              onDeleted: () {
                setState(() => _focus = null);
                _schedule();
              },
            ),
          ),
        ),
      if (_portrait != null) ..._portraitBox(l, _portrait!),
      if (_progress != null) _progressBox(l),
      if (_started && _stale && _progress == null && _error == null && !(_debounce?.isActive ?? false))
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_results != null) ...[NoticeBox(text: l.resultOutdated), const SizedBox(height: 8)],
              OutlinedButton.icon(onPressed: _regenerate, icon: const Icon(Icons.refresh), label: Text(l.updatePreview)),
            ],
          ),
        ),
      if (_error != null) ...[
        NoticeBox(text: l.errorEngine, warning: true, icon: Icons.error_outline),
        const SizedBox(height: 8),
        OutlinedButton.icon(onPressed: _regenerate, icon: const Icon(Icons.refresh), label: Text(l.retry)),
        const SizedBox(height: 8),
      ],
    ];
    if (res != null) {
      final cards = [for (final m in PaletteMode.values) _optionCard(l, m, res[m])];
      children.add(
        LayoutBuilder(
          builder: (context, c) {
            if (c.maxWidth > 640) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [for (final w in cards) Expanded(child: w)],
              );
            }
            return Column(children: cards);
          },
        ),
      );
      final sel = res[_selected];
      if (sel != null && sel.ok && sel.uniqueSourceColors < sel.requestedColors) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: NoticeBox(text: l.uniqueColorsNote(sel.uniqueSourceColors)),
          ),
        );
      }
      final pace = app.effectivePace();
      if (sel != null && sel.ok && pace != null) {
        final h = sel.stats.stitches / pace;
        children.add(Padding(padding: const EdgeInsets.only(top: 8), child: Text(l.timeEstimate(fmtNum(context, h, decimals: 1)))));
      }
      children.add(
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(l.screenColorNotice, style: Theme.of(context).textTheme.bodySmall),
        ),
      );
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
  }

  List<Widget> _portraitBox(AppLocalizations l, PortraitTemplate p) {
    final text = PortraitText(p);
    final fits = text.fits(_width, _height);
    final need = fits ? null : text.widthFor(aspect: _aspect, from: _width, max: _maxWidth);
    return [
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Align(
          alignment: Alignment.centerLeft,
          child: ActionChip(
            avatar: PortraitShapeIcon(p.shape),
            avatarBoxConstraints: _chipIcon,
            label: Text([l.portraitActive(portraitShapeName(l, p.shape)), ...p.lines].join(' · '), softWrap: true, maxLines: 4),
            tooltip: l.portraitEditText,
            onPressed: _editPortrait,
          ),
        ),
      ),
      if (!fits) ...[
        NoticeBox(text: need == null ? l.portraitTextTooLong : l.portraitTextTooSmall(need, otherAxis(need, _aspect)), warning: true),
        const SizedBox(height: 8),
        // "Bu ölçüyü aşma" açıkken desen kendiliğinden büyütülmez; kararı kullanıcı verir.
        if (need != null && !(_sizeMode == SizeMode.physical && _noExceed)) ...[
          OutlinedButton.icon(
            onPressed: () {
              final unit = AppScope.read(context).unit;
              setState(() {
                _width = need;
                _physical = FabricCalc.toUnit(FabricCalc.finishedCm(_width, _count), unit);
                _physCtl.text = fmtInput(context, _physical, decimals: 1);
              });
              _regenerate();
            },
            icon: const Icon(Icons.open_in_full),
            label: Text(l.portraitResize(need, otherAxis(need, _aspect))),
          ),
          const SizedBox(height: 8),
        ],
      ] else if (text.motifDropped(_width, _height)) ...[
        NoticeBox(text: l.portraitMotifDropped),
        const SizedBox(height: 8),
      ],
    ];
  }

  Widget _progressBox(AppLocalizations l) {
    final p = _progress!;
    final stage = switch (p.$1) {
      EngineStage.decoding || EngineStage.sampling => l.stageSampling,
      EngineStage.quantizing => l.stageQuantizing,
      EngineStage.matching => l.stageMatching,
      EngineStage.cleaning || EngineStage.done => l.stageCleaning,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${l.generating} $stage'),
                const SizedBox(height: 4),
                LinearProgressIndicator(value: p.$2.clamp(0.02, 1)),
              ],
            ),
          ),
          IconButton(
            tooltip: l.cancel,
            icon: const Icon(Icons.close),
            onPressed: () {
              _job?.cancel();
              setState(() => _progress = null);
            },
          ),
        ],
      ),
    );
  }

  Widget _optionCard(AppLocalizations l, PaletteMode m, PatternResult? r) {
    final selected = _selected == m;
    final cs = Theme.of(context).colorScheme;
    final title = switch (m) {
      PaletteMode.detailed => l.modeDetailed,
      PaletteMode.economic => l.modeEconomic,
      PaletteMode.owned => l.modeOwned,
    };
    final hint = switch (m) {
      PaletteMode.detailed => l.modeDetailedHint,
      PaletteMode.economic => l.modeEconomicHint(_newLimit),
      PaletteMode.owned => l.modeOwnedHint,
    };
    Widget body;
    if (r == null) {
      body = const SizedBox(height: 80);
    } else if (!r.ok) {
      final emptyList = AppScope.read(context).inventory.isEmpty;
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NoticeBox(text: emptyList ? l.inventoryEmptyHint : l.noneOwnedHint),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () async {
              await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const InventoryScreen()));
              _regenerate();
            },
            child: Text(emptyList ? l.addThreads : l.menuInventory),
          ),
          if (emptyList) ...[const SizedBox(height: 6), OutlinedButton(onPressed: _useSamplePalette, child: Text(l.useSamplePalette))],
        ],
      );
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Çok uzun kadraj (panorama, dar şerit) kartı ekran boyunca uzatmaz.
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 460),
            child: Center(
              heightFactor: 1, // kısa desende kart boşuna uzamasın
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: GridPreview(grid: r.grid, colors: [for (final t in r.palette) t.rgb], focus: _focus),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(l.colorsLabel(r.palette.length), style: const TextStyle(fontWeight: FontWeight.w700)),
          Text(l.newCodesLabel(r.newKeys.length)),
          if (m != PaletteMode.detailed) ..._stockLines(l, r),
          Text(l.isolatedLabel(r.stats.isolated)),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text(l.details, style: Theme.of(context).textTheme.bodySmall),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(l.deltaDetails(fmtNum(context, r.meanDeltaE, decimals: 2), fmtNum(context, r.p95DeltaE, decimals: 2))),
              ),
              Align(alignment: Alignment.centerLeft, child: Text(l.rowChangesLabel(r.stats.rowColorChanges))),
              // Üretim sırasındaki temizliğin değiştirdiği ilmek sayısı; "Detaylı" seçilirse hiçbiri değişmez.
              if (r.cleanupChanged.isNotEmpty) Align(alignment: Alignment.centerLeft, child: Text(l.cleanupResult(r.cleanupChanged.length))),
              Align(alignment: Alignment.centerLeft, child: Text(l.stitchesLabel(r.stats.stitches))),
            ],
          ),
        ],
      );
    }
    // Seçim kenarlık ve simgeyle gösterilir; ekran okuyucuya da "seçili" olarak bildirilir.
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: selected ? cs.primary : cs.outline.withValues(alpha: 0.4), width: selected ? 2.5 : 1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => setState(() => _selected = m),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off, color: selected ? cs.primary : null, size: 20),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
                Text(hint, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 8),
                body,
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Ekonomik ve elimdekilerle: "elimde var" yeterli demek değildir. Yetmeyen ve bilinmeyen
  /// miktarlar, girilmişse alışveriş tutarı gösterilir.
  List<Widget> _stockLines(AppLocalizations l, PatternResult r) {
    final app = AppScope.read(context);
    final counts = r.grid.countsPerColor(r.palette.length);
    final sum = ShoppingSummary.of([
      for (var i = 0; i < r.palette.length; i++)
        shoppingFor(estimateNeed(stitches: counts[i], count: _count, cal: app.calibration), app.inventoryFor(r.palette[i].key)),
    ]);
    return [
      if (sum.short > 0) Text(l.shortCodesLabel(sum.short)),
      if (sum.unknownStock > 0) Text(l.unknownCodesLabel(sum.unknownStock)),
      for (final e in sum.totals.entries) Text(l.totalPrice('${fmtNum(context, e.value, decimals: 2)} ${e.key}'.trim())),
      if (sum.totals.isNotEmpty && sum.unknownPrice > 0) Text(l.priceUnknownItems(sum.unknownPrice)),
    ];
  }

  /// Envanter boşsa: kullanıcı onayıyla temel demo renklerini "elimde var" olarak ekler.
  Future<void> _useSamplePalette() async {
    final app = AppScope.read(context);
    final picks = samplePaletteKeys(app.catalog.threads);
    for (final t in app.catalog.threads.where((t) => picks.contains(t.key))) {
      if (!app.canAddInventory) break;
      await app.upsertInventory(InventoryEntry(brand: t.brand, code: t.code, name: t.name, owned: true));
    }
    _regenerate();
  }
}

/// Envanter boşken önerilen küçük demo başlangıç paleti: nötrler + ana renk ailelerinin orta tonları.
Set<String> samplePaletteKeys(List<ThreadColor> catalog) {
  if (catalog.isEmpty) return {};
  final picks = <String>{};
  final step = (catalog.length / 15).ceil().clamp(1, catalog.length);
  for (var i = 0; i < catalog.length && picks.length < 15; i += step) {
    picks.add(catalog[i].key);
  }
  return picks;
}
