import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../adapters/file_adapter.dart';
import '../../app/project_controller.dart';
import '../../app/scope.dart';
import '../../domain/access.dart';
import '../../domain/csv_import.dart';
import '../../domain/thread.dart';
import '../../domain/thread_estimate.dart';
import '../../l10n/gen/app_localizations.dart';
import '../widgets/common.dart';
import '../widgets/paywall.dart';
import 'bulk_threads_screen.dart' show markThreads;

/// Bu desen için iplik ihtiyacı, stok durumu ve alışveriş listesi.
class MaterialsTab extends StatelessWidget {
  const MaterialsTab({super.key, required this.controller});
  final ProjectController controller;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final l = context.l;
    final c = controller;
    final counts = c.counts;
    final cal = app.calibration;
    final lines = <(int, ThreadColor, ShoppingLine)>[];
    for (var i = 0; i < c.rev.palette.length; i++) {
      final t = c.rev.palette[i].thread;
      final need = estimateNeed(stitches: counts[i], count: c.rev.settings.count, cal: cal);
      lines.add((i, t, shoppingFor(need, app.inventoryFor(t.key))));
    }
    final sum = ShoppingSummary.of([for (final (_, _, s) in lines) s]);
    // Eksik kod ile yetersiz miktar ayrı listelenir.
    final groups = [
      (StockState.notOwned, Icons.add_shopping_cart, l.groupMissing),
      (StockState.short, Icons.warning_amber_outlined, l.groupShort),
      (StockState.unknownStock, Icons.help_outline, l.groupUnknown),
      (StockState.enough, Icons.check_circle_outline, l.groupEnough),
    ];
    final calibrated = cal.metersPer100Stitches != null;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(l.materialsTitle, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        NoticeBox(text: calibrated ? l.calibratedEstimate : l.roughEstimate, icon: Icons.straighten),
        if (c.rev.palette.any((p) => p.thread.isDemo)) ...[const SizedBox(height: 8), NoticeBox(text: l.demoNotice, warning: true)],
        const SizedBox(height: 8),
        for (final (state, icon, title) in groups)
          if (lines.any((e) => e.$3.state == state)) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 12, 0, 4),
              child: Semantics(
                header: true,
                child: Row(
                  children: [
                    Icon(icon, size: 20),
                    const SizedBox(width: 8),
                    Expanded(child: Text('$title (${lines.where((e) => e.$3.state == state).length})', style: Theme.of(context).textTheme.titleSmall)),
                  ],
                ),
              ),
            ),
            if (state == StockState.notOwned && lines.where((e) => e.$3.state == state).length > 1)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  icon: const Icon(Icons.playlist_add_check),
                  label: Text(l.materialsAllOwned),
                  onPressed: () => markThreads(context, [
                    for (final (_, t, s) in lines)
                      if (s.state == state) t,
                  ]),
                ),
              ),
            for (final (i, t, s) in lines)
              if (s.state == state) _line(context, l, i, t, s, counts[i]),
          ],
        const Divider(height: 32),
        if (!sum.anyToBuy) Text(sum.unknownStock > 0 ? l.shoppingUncertain : l.noShoppingNeeded),
        for (final e in sum.totals.entries) Text(l.totalPrice('${fmtNum(context, e.value, decimals: 2)} ${e.key}'.trim())),
        if (sum.unknownPrice > 0) Text(l.priceUnknownItems(sum.unknownPrice)),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          icon: const Icon(Icons.table_view_outlined),
          label: Text(app.limits.shoppingCsv ? l.exportShoppingCsv : '${l.exportShoppingCsv} · Pro'),
          onPressed: () => _exportCsv(context, lines, counts),
        ),
        const SizedBox(height: 8),
        Text(l.screenColorNotice, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  Widget _line(BuildContext context, AppLocalizations l, int i, ThreadColor t, ShoppingLine s, int stitches) {
    final app = AppScope.read(context);
    final m = fmtNum(context, s.need.singleStrandMeters, decimals: 1);
    final status = switch (s.state) {
      StockState.enough => l.statusEnough,
      StockState.short => l.statusShort(fmtNum(context, s.shortfallMeters ?? 0, decimals: 1)),
      StockState.unknownStock => l.statusUnknown,
      StockState.notOwned => l.statusNotOwned,
    };
    final buy = (s.state == StockState.short || s.state == StockState.notOwned)
        ? (s.skeinsToBuy == null ? l.capacityUnknown : l.buySkeins(s.skeinsToBuy!))
        : null;
    final inv = app.inventoryFor(t.key);
    final cs = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
        child: Row(
          children: [
            ColorBox(rgb: t.rgb, symbol: controller.rev.palette[i].symbol, size: 36),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${demoLabel(t)} · ${context.threadName(t)}', style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text('${t.hex} · ${l.stitchesLabel(fmtNum(context, stitches))} · ${l.needLabel(m)}'),
                  Text(
                    buy == null ? status : '$status · $buy',
                    style: TextStyle(color: s.state == StockState.enough ? cs.primary : (s.state == StockState.short ? cs.error : null)),
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              tooltip: l.threadOptions(demoLabel(t)),
              onSelected: (v) async {
                if (v == 'owned') {
                  if (inv == null && !app.canAddInventory) {
                    await showPaywall(context, reasons: const [ProReason.inventory]);
                    if (!app.canAddInventory) return;
                  }
                  await app.upsertInventory(app.entryFor(t).copyWith(owned: true));
                } else if (v == 'notOwned' && inv != null) {
                  // Yanlış işaret buradan düzeltilir; kayıt ve bilgileri listede kalır.
                  await app.upsertInventory(inv.copyWith(owned: false));
                } else if (v == 'amount' && context.mounted) {
                  final amount = await askAmount(context, inv?.stockMeters);
                  if (amount == null) return;
                  if (inv == null && !app.canAddInventory) {
                    if (!context.mounted) return;
                    await showPaywall(context, reasons: const [ProReason.inventory]);
                    if (!app.canAddInventory) return;
                  }
                  await app.upsertInventory(app.entryFor(t).copyWith(owned: true, stockMeters: amount.$1, clearStock: amount.$1 == null));
                }
              },
              itemBuilder: (_) => [
                if (inv == null || !inv.owned) PopupMenuItem(value: 'owned', child: Text(l.markOwned)),
                if (inv != null && inv.owned) PopupMenuItem(value: 'notOwned', child: Text(l.markNotOwned)),
                PopupMenuItem(value: 'amount', child: Text(l.setAmount)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _exportCsv(BuildContext context, List<(int, ThreadColor, ShoppingLine)> lines, List<int> counts) async {
    final app = AppScope.read(context);
    final names = {for (final (_, t, _) in lines) t.key: context.threadName(t)};
    if (!app.limits.shoppingCsv) {
      final r = await showPaywall(context, reasons: const [ProReason.shoppingCsv]);
      if (r != PaywallChoice.purchased || !app.limits.shoppingCsv) return;
    }
    final rows = <List<String>>[
      ['brand', 'code', 'name', 'hex', 'demo', 'stitches', 'needSingleStrandM', 'haveM', 'status', 'skeinsToBuy', 'unitPrice', 'currency'],
      for (final (i, t, s) in lines)
        [
          t.brand,
          t.code,
          names[t.key]!,
          t.hex,
          t.isDemo ? 'DEMO' : '',
          '${counts[i]}',
          s.need.singleStrandMeters.toStringAsFixed(2),
          s.haveMeters?.toStringAsFixed(2) ?? '',
          s.state.name,
          s.skeinsToBuy?.toString() ?? '',
          s.unitPrice?.toString() ?? '',
          s.currency ?? '',
        ],
    ];
    final bytes = Uint8List.fromList(utf8.encode('\uFEFF${toCsv(rows)}\n'));
    await app.files.share(bytes, '${safeFileName(controller.project.name)}-shopping.csv', 'text/csv');
  }
}

/// Miktar sor: (null) = iptal; (null,) = bilinmiyor; (x,) = metre.
Future<(double?,)?> askAmount(BuildContext context, double? current) async {
  final l = context.l;
  final ctl = TextEditingController(text: current == null ? '' : current.toString());
  return showDialog<(double?,)>(
    context: context,
    builder: (ctx) => DisposeWithDialog(
      controllers: [ctl],
      child: AlertDialog(
        title: Text(l.amountLabel),
        content: TextField(
          controller: ctl,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(hintText: l.amountUnknown, suffixText: 'm'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, (null,)), child: Text(l.amountUnknown)),
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
          FilledButton(
            onPressed: () {
              final v = double.tryParse(ctl.text.replaceAll(',', '.'));
              if (v == null || v < 0) {
                Navigator.pop(ctx, (null,));
              } else {
                Navigator.pop(ctx, (v,));
              }
            },
            child: Text(l.save),
          ),
        ],
      ),
    ),
  );
}
