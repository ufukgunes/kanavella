import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import '../../adapters/background_tasks.dart';
import '../../adapters/file_adapter.dart';
import '../../adapters/pdf_export.dart';
import '../../app/project_controller.dart';
import '../../app/scope.dart';
import '../../domain/access.dart';
import '../../l10n/gen/app_localizations.dart';

import '../widgets/common.dart';
import '../widgets/image_share.dart';
import '../widgets/paywall.dart';
import 'film_screen.dart';

PdfStrings pdfStringsFor(AppLocalizations l, String unit) => PdfStrings(
  patternSize: l.patternSizeLabel,
  fabricSize: l.fabricCutLabel,
  shoppingSize: l.shoppingLabel,
  fabricCount: l.fabricCount,
  stitches: l.pdfStitches,
  colors: l.pdfColors,
  key: l.pdfKey,
  symbol: l.pdfSymbol,
  brand: l.pdfBrand,
  code: l.pdfCode,
  name: l.pdfName,
  pageOf: (p, t) => l.pdfPageOf(p, t),
  chartPage: (i, t) => l.pdfChartPage(i, t),
  columnsRows: (c0, c1, r0, r1) => l.pdfColumnsRows(c0, c1, r0, r1),
  pageMap: l.pdfPageMap,
  demoWarning: l.demoNotice,
  screenWarning: l.screenColorNotice,
  pageShort: (p) => l.pdfPageShort(p),
  createdWith: l.pdfCreatedWith,
  highlightOf: (c) => l.pdfHighlightOf(c),
  unitLabel: unit,
  stitchesUnit: l.pdfStitchesUnit,
  decimalSeparator: l.localeName.startsWith('en') ? '.' : ',',
  lang: l.localeName.split('_').first,
);

class ShareTab extends StatefulWidget {
  const ShareTab({super.key, required this.controller});
  final ProjectController controller;

  @override
  State<ShareTab> createState() => _ShareTabState();
}

class _ShareTabState extends State<ShareTab> {
  bool _letter = false;
  bool _largePrint = false;
  bool _colorCells = false;

  /// Vurgulanan iplik; revizyon değişip renk sırası kayınca da aynı ipliği gösterir.
  String? _highlightKey;
  bool _busy = false;

  /// PDF hazırlanıyor. İptal edilirse veya yerine yenisi başlarsa süren işin sonucu atılır.
  bool _pdfBusy = false;
  int _pdfRun = 0;
  bool _includePhoto = false;

  ProjectController get c => widget.controller;

  int? get _highlight {
    final i = c.rev.palette.indexWhere((p) => p.thread.key == _highlightKey);
    return i < 0 ? null : i;
  }

  int get _cellsPerPage {
    final twoChar = c.rev.palette.any((p) => p.symbol.length > 1);
    var n = _largePrint ? 25 : 40;
    if (twoChar) n = n > 30 ? 30 : n;
    return n;
  }

  Future<bool> _requirePro(ProReason r, bool Function() allowed) async {
    if (allowed()) return true;
    final choice = await showPaywall(context, reasons: [r]);
    return choice == PaywallChoice.purchased && allowed();
  }

  Future<void> _buildPdf() async {
    final app = AppScope.read(context);
    final l = context.l;
    final run = ++_pdfRun;
    setState(() {
      _busy = true;
      _pdfBusy = true;
    });
    try {
      await c.flush();
      final regular = (await rootBundle.load('assets/fonts/NotoSans-Regular.ttf')).buffer.asUint8List();
      final bold = (await rootBundle.load('assets/fonts/NotoSans-Bold.ttf')).buffer.asUint8List();
      final res = await buildPatternPdfInBackground((
        title: c.project.name,
        revision: c.rev,
        regularFont: regular,
        boldFont: bold,
        strings: pdfStringsFor(l, unitLabel(l, app.unit)),
        options: PdfOptions(
          format: _letter ? PdfPageFormat.letter : PdfPageFormat.a4,
          cellsPerPage: _cellsPerPage,
          colorCells: _colorCells,
          highlightColor: _highlight,
          unit: app.unit,
        ),
        demoCatalog: c.rev.palette.any((p) => p.thread.isDemo),
      ));
      if (!mounted || run != _pdfRun) return; // iptal edildi
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PdfPreviewScreen(bytes: res.bytes, fileName: '${safeFileName(c.project.name)}.pdf'),
        ),
      );
    } on PdfExportException catch (e) {
      if (!mounted || run != _pdfRun) return;
      showSnack(context, switch (e.error) {
        PdfExportError.missingGlyph => l.pdfMissingGlyph(e.detail ?? '?'),
        PdfExportError.duplicateSymbol => l.pdfDuplicate,
        PdfExportError.emptyPattern => l.pdfEmpty,
      });
    } catch (e) {
      if (mounted && run == _pdfRun) showSnack(context, l.errorGeneric('$e'));
    } finally {
      if (mounted && run == _pdfRun) {
        setState(() {
          _busy = false;
          _pdfBusy = false;
        });
      }
    }
  }

  void _cancelPdf() {
    _pdfRun++;
    setState(() {
      _busy = false;
      _pdfBusy = false;
    });
  }

  Future<void> _exportBackup() async {
    final app = AppScope.read(context);
    final l = context.l;
    setState(() => _busy = true);
    try {
      await c.flush();
      final revs = await c.listRevisions();
      final source = _includePhoto ? await app.repo.getSource(c.project.id) : null;
      final (bytes, summary) = await exportVerifiedBackup((project: c.project, revisions: revs, view: c.view, source: source));
      final saved = await app.files.save(bytes, '${safeFileName(c.project.name)}.kanavella', 'application/zip');
      if (saved) {
        await c.markBackedUp();
        if (mounted) {
          showSnack(context, summary.omittedRevisions == 0 ? l.backupSaved : '${l.backupSaved} ${l.backupOmitted(summary.omittedRevisions)}');
        }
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
    final app = AppScope.of(context);
    final plan = planChart(c.rev.grid.width, c.rev.grid.height, _cellsPerPage);
    final lim = app.limits;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(l.pdfTitle, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(l.paperSize),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('A4')),
                ButtonSegment(value: true, label: Text('Letter')),
              ],
              selected: {_letter},
              onSelectionChanged: (s) => setState(() => _letter = s.first),
            ),
          ],
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(lim.largePrintPdf ? l.largePrint : '${l.largePrint} · Pro'),
          subtitle: Text('${l.cellsPerPage}: $_cellsPerPage'),
          value: _largePrint,
          onChanged: (v) async {
            if (v && !await _requirePro(ProReason.pdfExtras, () => app.limits.largePrintPdf)) return;
            setState(() => _largePrint = v);
          },
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(lim.largePrintPdf ? l.colorCells : '${l.colorCells} · Pro'),
          value: _colorCells,
          onChanged: (v) async {
            if (v && !await _requirePro(ProReason.pdfExtras, () => app.limits.largePrintPdf)) return;
            setState(() => _colorCells = v);
          },
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(lim.largePrintPdf ? l.highlightColor : '${l.highlightColor} · Pro'),
            DropdownButton<int?>(
              isExpanded: true,
              value: _highlight,
              items: [
                DropdownMenuItem<int?>(value: null, child: Text(l.allColors)),
                for (var i = 0; i < c.rev.palette.length; i++)
                  DropdownMenuItem<int?>(
                    value: i,
                    child: Row(
                      children: [
                        ColorBox(rgb: c.rev.palette[i].thread.rgb, size: 18),
                        const SizedBox(width: 6),
                        Flexible(child: Text(demoLabel(c.rev.palette[i].thread), overflow: TextOverflow.ellipsis)),
                      ],
                    ),
                  ),
              ],
              onChanged: (v) async {
                if (v != null && !await _requirePro(ProReason.pdfExtras, () => app.limits.largePrintPdf)) return;
                setState(() => _highlightKey = v == null || v >= c.rev.palette.length ? null : c.rev.palette[v].thread.key);
              },
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(l.pdfContents(plan.blocks.length)),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: _busy ? null : _buildPdf,
          icon: _busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.picture_as_pdf_outlined),
          label: Text(l.pdfPreview),
        ),
        if (_pdfBusy)
          Row(
            children: [
              Expanded(child: Text(l.pdfPreparing, style: Theme.of(context).textTheme.bodySmall)),
              TextButton(onPressed: _cancelPdf, child: Text(l.cancel)),
            ],
          ),
        const Divider(height: 40),
        ImageShareSection(controller: c),
        const Divider(height: 40),
        Text(l.filmTitle, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 4),
        if (c.rev.order.knows(c.rev.progress)) ...[
          Text(l.filmHint, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          OutlinedButton.icon(onPressed: () => FilmScreen.open(context, c), icon: const Icon(Icons.play_circle_outline), label: Text(l.filmWatch)),
        ] else
          Text(l.filmEmpty, style: Theme.of(context).textTheme.bodySmall),
        const Divider(height: 40),
        Text(l.backupTitle, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(l.deviceOnlyNote, style: Theme.of(context).textTheme.bodySmall),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l.backupIncludePhoto),
          subtitle: Text(_includePhoto ? l.backupPhotoIncluded : l.backupPhotoExcluded),
          value: _includePhoto,
          onChanged: (v) => setState(() => _includePhoto = v),
        ),
        Text(l.backupContents(c.project.revisionIds.length)),
        Text(l.noEntitlementFromBackup, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 8),
        Text(
          c.project.lastBackupAt == null ? l.neverBackedUp : l.lastBackup(fmtDate(context, c.project.lastBackupAt!)),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(onPressed: _busy ? null : _exportBackup, icon: const Icon(Icons.save_alt), label: Text(l.backupExport)),
      ],
    );
  }
}

/// PDF sayfalarını rasterleştirip gösterir; paylaş/kaydet.
class PdfPreviewScreen extends StatefulWidget {
  const PdfPreviewScreen({super.key, required this.bytes, required this.fileName});
  final Uint8List bytes;
  final String fileName;

  @override
  State<PdfPreviewScreen> createState() => _PdfPreviewScreenState();
}

class _PdfPreviewScreenState extends State<PdfPreviewScreen> {
  /// Kaydetme ve paylaşma hatası (izin, dolu depolama) sessiz kalmaz.
  Future<void> _run(Future<bool> Function(FileAdapter files) op, {String? done}) async {
    final l = context.l;
    try {
      final ok = await op(AppScope.read(context).files);
      if (ok && done != null && mounted) showSnack(context, done);
    } catch (e) {
      if (mounted) showSnack(context, l.errorGeneric('$e'));
    }
  }

  Future<void> _save() => _run((f) => f.save(widget.bytes, widget.fileName, 'application/pdf'), done: context.l.pdfSaved);

  Future<void> _share() => _run((f) async {
    await f.share(widget.bytes, widget.fileName, 'application/pdf');
    return true;
  });

  final List<Uint8List> _pages = [];
  bool _done = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _raster();
  }

  Future<void> _raster() async {
    try {
      await for (final page in Printing.raster(widget.bytes, dpi: 96)) {
        final png = await page.toPng();
        if (!mounted) return;
        setState(() => _pages.add(png));
      }
    } catch (e) {
      _error = e;
    }
    if (mounted) setState(() => _done = true);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.pdfTitle),
        actions: [
          IconButton(tooltip: l.saveToDevice, icon: const Icon(Icons.download_outlined), onPressed: _save),
          IconButton(tooltip: l.share, icon: const Icon(Icons.ios_share), onPressed: _share),
        ],
      ),
      body: _pages.isEmpty
          ? Center(
              child: _done
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_error == null ? l.pdfNoPreview : l.errorGeneric('$_error'), textAlign: TextAlign.center),
                          const SizedBox(height: 12),
                          FilledButton(onPressed: _save, child: Text(l.saveToDevice)),
                        ],
                      ),
                    )
                  : const CircularProgressIndicator(),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _pages.length + (_done ? 0 : 1),
              itemBuilder: (_, i) {
                if (i >= _pages.length) {
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 820),
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      child: Semantics(
                        label: l.pdfPageOf(i + 1, _pages.length),
                        child: Image.memory(_pages[i], fit: BoxFit.contain, filterQuality: FilterQuality.medium),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
