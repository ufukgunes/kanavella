import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../adapters/file_adapter.dart';
import '../../app/app_controller.dart';
import '../../app/scope.dart';
import '../../domain/access.dart';
import '../../domain/csv_import.dart';
import '../../domain/inventory.dart';
import '../../domain/thread.dart';
import '../../domain/thread_estimate.dart';
import '../../l10n/gen/app_localizations.dart';
import '../widgets/color_dialog.dart';
import '../widgets/common.dart';
import '../widgets/paywall.dart';
import 'bulk_threads_screen.dart';
import 'materials_tab.dart' show askAmount;
import 'project_screen.dart' show pickThread;

/// "Elimdeki iplikler": katalogdan ekleme, CSV içe aktarma (önizleme + geri alma), kalibrasyon.
class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  String _q = '';

  Future<bool> _ensureRoom(AppController app) async {
    if (app.canAddInventory) return true;
    await showPaywall(context, reasons: const [ProReason.inventory]);
    return app.canAddInventory;
  }

  Future<void> _addFromCatalog() async {
    final app = AppScope.read(context);
    if (!await _ensureRoom(app) || !mounted) return;
    final t = await pickThread(context, app);
    if (t == null) return;
    await app.upsertInventory(app.entryFor(t).copyWith(owned: true));
  }

  Future<void> _importCsv() async {
    final app = AppScope.read(context);
    final l = context.l;
    final PickedFile? f;
    try {
      f = await app.files.pickCsv();
    } on FileTooLargeException {
      if (mounted) showSnack(context, l.backupErrTooLarge);
      return;
    } catch (_) {
      if (mounted) showSnack(context, l.errorFileRead);
      return;
    }
    if (f == null || !mounted) return;
    final text = decodeCsvBytes(f.bytes, turkish: l.localeName.startsWith('tr'));
    final preview = previewCsv(text, existingKeys: {for (final e in app.inventory) e.key});
    var owned = true;
    final go = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.csvPreviewTitle),
        content: SizedBox(
          width: 480,
          child: preview.ok
              ? SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(l.csvRowsOk(preview.entries.length), style: const TextStyle(fontWeight: FontWeight.w700)),
                      if (preview.updates > 0) Text(l.csvRowsUpdate(preview.updates)),
                      Text(l.csvRowsBad(preview.issues.length)),
                      const SizedBox(height: 8),
                      for (final i in preview.issues.take(30)) Text(l.csvErrorLine(i.line, _csvError(l, i)), style: Theme.of(ctx).textTheme.bodySmall),
                      if (app.limits.maxInventory != null) ...[
                        const SizedBox(height: 8),
                        Text(l.inventoryLimit(app.inventory.length, app.limits.maxInventory!)),
                      ],
                      const SizedBox(height: 8),
                      for (final e in preview.entries.take(8))
                        Row(
                          children: [
                            ColorBox(rgb: e.rgb ?? 0xCCCCCC, size: 16),
                            const SizedBox(width: 6),
                            Expanded(child: Text('${e.brand} ${e.code} ${e.name}')),
                          ],
                        ),
                      if (preview.ownedInFile)
                        Padding(padding: const EdgeInsets.only(top: 8), child: Text(l.csvOwnedInFile))
                      else if (preview.entries.isNotEmpty)
                        StatefulBuilder(
                          builder: (_, set) => SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            value: owned,
                            title: Text(l.csvMarkOwned),
                            subtitle: Text(l.csvMarkOwnedHint),
                            onChanged: (v) => set(() => owned = v),
                          ),
                        ),
                    ],
                  ),
                )
              : Text(l.csvHeaderMissing(preview.headerError ?? '')),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
          if (preview.ok && preview.entries.isNotEmpty) FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.apply)),
        ],
      ),
    );
    if (go != true) return;
    final n = await app.applyCsvImport(preview, owned: owned);
    if (!mounted) return;
    showUndoSnack(
      context,
      // Ücretsiz sınır yüzünden alınmayan satırlar sessiz kalmasın.
      n < preview.entries.length && app.limits.maxInventory != null
          ? '${l.csvImported(n)} · ${l.inventoryLimit(app.inventory.length, app.limits.maxInventory!)}'
          : l.csvImported(n),
      app.undoBulkChange,
    );
  }

  Future<void> _exportCsv() async {
    final app = AppScope.read(context);
    final l = context.l;
    try {
      final bytes = Uint8List.fromList(utf8.encode('\uFEFF${app.exportInventoryCsv()}\n'));
      final saved = await app.files.save(bytes, 'kanavella-${safeFileName(l.inventoryTitle)}.csv', 'text/csv');
      if (saved && mounted) showSnack(context, l.listSaved);
    } catch (e) {
      if (mounted) showSnack(context, l.errorGeneric('$e'));
    }
  }

  String _csvError(AppLocalizations l, CsvRowIssue i) => switch (i.error) {
    CsvRowError.missingBrand => l.csvErrBrand,
    CsvRowError.missingCode => l.csvErrCode,
    CsvRowError.badColor => l.csvErrColor(i.value ?? ''),
    CsvRowError.badNumber => l.csvErrNumber,
    CsvRowError.duplicate => l.csvErrDuplicate(i.value ?? ''),
    CsvRowError.columnCount => l.csvErrColumns,
  };

  Future<void> _edit(InventoryEntry e) async {
    final app = AppScope.read(context);
    final l = context.l;
    final len = TextEditingController(text: e.skeinLengthM?.toString() ?? '');
    final strands = TextEditingController(text: e.skeinStrands?.toString() ?? '');
    final price = TextEditingController(text: e.unitPrice?.toString() ?? '');
    final cur = TextEditingController(text: e.currency ?? '');
    var separable = e.separable;
    // Katalogdaki ipliğin rengi katalogdan gelir; kendi eklediğin ipliğin rengi burada düzeltilir.
    var rgb = app.catalog.byKey(e.key) == null ? e.rgb : null;
    // Metraj ve tel sıfırdan büyük olmalı; boş ya da geçersiz değer "bilinmiyor" demektir.
    double? parse(TextEditingController c, {bool zeroOk = false}) {
      final v = double.tryParse(c.text.trim().replaceAll(',', '.'));
      return v == null || !v.isFinite || v < 0 || (v == 0 && !zeroOk) ? null : v;
    }

    final decimal = [FilteringTextInputFormatter.allow(RegExp('[0-9.,]'))];
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => DisposeWithDialog(
        controllers: [len, strands, price, cur],
        child: StatefulBuilder(
          builder: (ctx, set) => AlertDialog(
            title: Text('${e.brand} ${e.code}'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (rgb case final current?)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: ColorBox(rgb: current),
                      title: Text(l.bulkPickColor(e.code)),
                      onTap: () async {
                        final v = await askColor(ctx, title: l.bulkPickColor(e.code), initial: current);
                        if (v != null && ctx.mounted) set(() => rgb = v);
                      },
                    ),
                  TextField(
                    controller: len,
                    inputFormatters: decimal,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(labelText: l.skeinLength),
                  ),
                  TextField(
                    controller: strands,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(labelText: l.skeinStrands),
                  ),
                  SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(l.separable), value: separable, onChanged: (v) => set(() => separable = v)),
                  TextField(
                    controller: price,
                    inputFormatters: decimal,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(labelText: l.unitPrice),
                  ),
                  TextField(
                    controller: cur,
                    maxLength: 3,
                    decoration: InputDecoration(labelText: l.currency),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
              FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.save)),
            ],
          ),
        ),
      ),
    );
    if (ok == true) {
      final p = parse(price, zeroOk: true);
      await app.upsertInventory(
        InventoryEntry(
          brand: e.brand,
          code: e.code,
          name: e.name,
          rgb: rgb ?? e.rgb,
          owned: e.owned,
          stockMeters: e.stockMeters,
          skeinLengthM: parse(len),
          skeinStrands: parse(strands)?.round(),
          separable: separable,
          unitPrice: p,
          currency: cur.text.trim().isEmpty ? null : cur.text.trim().toUpperCase(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final l = context.l;
    final q = _q.toLowerCase();
    final items =
        app.inventory.where((e) => q.isEmpty || e.code.toLowerCase().contains(q) || context.threadName(_thread(app, e)).toLowerCase().contains(q)).toList()
          ..sort((a, b) => compareThreads(_thread(app, a), _thread(app, b)));
    return PurchaseNoticeListener(
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.inventoryTitle),
          actions: [
            if (app.canUndoBulk) IconButton(tooltip: l.undoImport, onPressed: app.undoBulkChange, icon: const Icon(Icons.undo)),
            IconButton(tooltip: l.importCsv, onPressed: _importCsv, icon: const Icon(Icons.upload_file)),
            IconButton(tooltip: l.exportCsv, onPressed: app.inventory.isEmpty ? null : _exportCsv, icon: const Icon(Icons.download_outlined)),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _addFromCatalog,
          icon: const Icon(Icons.add),
          // Dar ekranda büyük yazı düğmeden taşmasın.
          label: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width - 100),
            child: OneLineLabel(l.addFromCatalog),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            if (app.limits.maxInventory != null) Text(l.inventoryLimit(app.inventory.length, app.limits.maxInventory!)),
            const SizedBox(height: 8),
            NoticeBox(text: l.demoNotice, warning: true),
            if (app.userThreads.isEmpty) ...[const SizedBox(height: 8), NoticeBox(text: l.csvOwnHint, icon: Icons.upload_file)],
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton.tonalIcon(
                icon: const Icon(Icons.playlist_add_check),
                label: Text(l.bulkTitle),
                onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const BulkThreadsScreen())),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l.searchHint, border: const OutlineInputBorder()),
              onChanged: (v) => setState(() => _q = v),
            ),
            const SizedBox(height: 8),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l.inventoryEmptyHint, textAlign: TextAlign.center),
              ),
            for (final e in items) _tile(app, l, e),
            const Divider(height: 32),
            _CalibrationCard(app: app),
          ],
        ),
      ),
    );
  }

  ThreadColor _thread(AppController app, InventoryEntry e) =>
      app.catalog.byKey(e.key) ?? ThreadColor(brand: e.brand, code: e.code, name: e.name, rgb: e.rgb ?? 0xCCCCCC);

  Widget _tile(AppController app, AppLocalizations l, InventoryEntry e) {
    final t = _thread(app, e);
    final stock = e.stockMeters == null ? l.amountUnknown : '${fmtNum(context, e.stockMeters!, decimals: 1)} m';
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 3),
      child: ListTile(
        leading: ColorBox(rgb: t.rgb),
        title: Text(demoLabel(t)),
        subtitle: Text('${context.threadName(t)} · $stock'),
        onTap: () => _edit(e),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Tooltip(
              message: l.ownedLabel,
              child: Checkbox(
                value: e.owned,
                onChanged: (v) => app.upsertInventory(e.copyWith(owned: v ?? false)),
              ),
            ),
            IconButton(
              tooltip: l.setAmount,
              icon: const Icon(Icons.straighten),
              onPressed: () async {
                final a = await askAmount(context, e.stockMeters);
                if (a == null) return;
                await app.upsertInventory(e.copyWith(stockMeters: a.$1, clearStock: a.$1 == null));
              },
            ),
            IconButton(tooltip: l.delete, icon: const Icon(Icons.delete_outline), onPressed: () => app.removeInventory(e.key)),
          ],
        ),
      ),
    );
  }
}

class _CalibrationCard extends StatefulWidget {
  const _CalibrationCard({required this.app});
  final AppController app;

  @override
  State<_CalibrationCard> createState() => _CalibrationCardState();
}

class _CalibrationCardState extends State<_CalibrationCard> {
  late final _per100 = TextEditingController(text: widget.app.calibration.metersPer100Stitches?.toString() ?? '');
  late final _pace = TextEditingController(text: widget.app.stitchesPerHour?.round().toString() ?? '');

  @override
  void dispose() {
    _per100.dispose();
    _pace.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = widget.app;
    final cal = app.calibration;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.calibration, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        TextField(
          controller: _per100,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: l.calPer100, hintText: l.calNotSet, border: const OutlineInputBorder()),
          onChanged: (v) {
            final x = double.tryParse(v.replaceAll(',', '.'));
            app.setCalibration(x == null || x <= 0 ? cal.copyWith(clearCalibration: true) : cal.copyWith(metersPer100Stitches: x));
          },
        ),
        const SizedBox(height: 8),
        LabeledSlider(
          label: l.calStrands,
          value: cal.strandsUsed.toDouble(),
          min: 1,
          max: 6,
          divisions: 5,
          onChanged: (v) => app.setCalibration(cal.copyWith(strandsUsed: v.round())),
        ),
        LabeledSlider(
          label: l.calWaste,
          value: cal.wastePct,
          min: 0,
          max: 50,
          divisions: 50,
          onChanged: (v) => app.setCalibration(cal.copyWith(wastePct: v.roundToDouble())),
        ),
        LabeledSlider(
          label: l.calBackTravel,
          value: cal.backTravelFactor,
          min: 0.5,
          max: 2,
          divisions: 15,
          display: fmtNum(context, cal.backTravelFactor, decimals: 1),
          onChanged: (v) => app.setCalibration(cal.copyWith(backTravelFactor: v)),
        ),
        LabeledSlider(
          label: l.calAllowance,
          value: cal.startEndAllowanceM,
          min: 0,
          max: 1,
          divisions: 20,
          display: fmtNum(context, cal.startEndAllowanceM, decimals: 2),
          onChanged: (v) => app.setCalibration(cal.copyWith(startEndAllowanceM: v)),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _pace,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: l.stitchesPerHour,
            hintText: l.calNotSet,
            // Boş bırakılırsa tahminlerde ölçülen hız kullanılır.
            helperText: switch (app.measuredPace()) {
              final pace? => l.measuredPace(fmtNum(context, pace.round())),
              null => null,
            },
            helperMaxLines: 3,
            border: const OutlineInputBorder(),
          ),
          onChanged: (v) {
            final x = double.tryParse(v);
            app.setStitchesPerHour(x == null || x <= 0 ? null : x);
          },
        ),
        const SizedBox(height: 8),
        Text(cal.metersPer100Stitches == null ? l.roughEstimate : l.calibratedEstimate, style: Theme.of(context).textTheme.bodySmall),
        Text(
          '≈ ${fmtNum(context, estimateNeed(stitches: 100, count: 14, cal: cal).singleStrandMeters, decimals: 2)} m / 100 · 14 ct',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
