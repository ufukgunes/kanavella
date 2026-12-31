import 'package:material_ui/material_ui.dart';

import '../../app/scope.dart';
import '../../designs/catalog.dart';
import '../../designs/design.dart';
import '../../designs/names.dart';
import '../../renderer/pattern_view.dart' show kFabricLight;
import '../widgets/common.dart';
import '../widgets/grid_preview.dart';
import '../widgets/pack_sheet.dart';
import 'design_screen.dart';

/// Hazır tasarımlar, paket paket. Her tasarımın önizlemesi açıktır; her pakette biri ücretsiz kullanılır.
class DesignsScreen extends StatelessWidget {
  const DesignsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = AppScope.of(context);
    return PurchaseNoticeListener(
      child: Scaffold(
        appBar: AppBar(title: OneLineLabel(l.designsTitle)),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(l.designsIntro),
              if (!app.canPurchaseHere) ...[const SizedBox(height: 12), NoticeBox(text: l.packNoStore)],
              const SizedBox(height: 12),
              for (final p in designPacks) ...[_PackCard(p), const SizedBox(height: 12)],
            ],
          ),
        ),
      ),
    );
  }
}

class _PackCard extends StatelessWidget {
  const _PackCard(this.pack);
  final DesignPack pack;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = AppScope.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final owned = app.ownsPack(pack);
    final price = app.products[pack.productId]?.price;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(header: true, child: Text(designName(pack.id, lang), style: Theme.of(context).textTheme.titleMedium)),
            Text([l.packCount(pack.designs.length), if (owned) l.packOwned].join(' · '), style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (context, box) {
                const gap = 8.0;
                // Büyük yazıda daha az sütun: adlar okunur kalsın. Sekiz desen 4 + 4 ya da tek sırada dizilir.
                final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
                final fit = ((box.maxWidth + gap) / (68 * scale + gap)).floor().clamp(2, pack.designs.length);
                final cols = fit > 4 && fit < pack.designs.length ? 4 : fit;
                final w = ((box.maxWidth - gap * (cols - 1)) / cols).floorToDouble();
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (final d in pack.designs)
                      SizedBox(
                        width: w,
                        child: _DesignTile(pack: pack, design: d, name: designName(d.id, lang)),
                      ),
                  ],
                );
              },
            ),
            if (!owned && app.canPurchaseHere) ...[
              const SizedBox(height: 10),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: FilledButton.tonalIcon(
                  onPressed: () => showPackSheet(context, pack),
                  icon: const Icon(Icons.lock_open_outlined),
                  label: Text(price == null ? l.packUnlock : '${l.packUnlock} · $price'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DesignTile extends StatelessWidget {
  const _DesignTile({required this.pack, required this.design, required this.name});
  final DesignPack pack;
  final Design design;
  final String name;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final cs = Theme.of(context).colorScheme;
    final owned = AppScope.of(context).ownsPack(pack);
    final state = owned ? null : (design == pack.sample ? l.designFree : l.designLocked);
    return Semantics(
      button: true,
      label: [name, ?state].join(', '),
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => DesignScreen(pack: pack, design: design),
          ),
        ),
        child: Column(
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: kFabricLight,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: cs.outlineVariant),
                ),
                child: Stack(
                  children: [
                    Center(
                      child: GridPreview(grid: design.grid, colors: design.colors, background: kFabricLight),
                    ),
                    if (state != null)
                      PositionedDirectional(
                        end: 0,
                        top: 0,
                        child: CircleAvatar(
                          radius: 9,
                          backgroundColor: design == pack.sample ? cs.secondary : cs.surface,
                          child: Icon(
                            design == pack.sample ? Icons.check : Icons.lock_outline,
                            size: 12,
                            color: design == pack.sample ? cs.onSecondary : cs.onSurface,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 2),
            OneLineLabel(name),
            if (state != null && design == pack.sample)
              DefaultTextStyle.merge(
                style: TextStyle(color: cs.secondary, fontWeight: FontWeight.w700),
                child: OneLineLabel(state),
              ),
          ],
        ),
      ),
    );
  }
}
