import 'package:material_ui/material_ui.dart';

import '../../app/scope.dart';
import '../../designs/catalog.dart';
import '../../designs/names.dart';
import 'common.dart';
import 'purchase_box.dart';

/// Tasarım paketi satın alma penceresi; paket açıldıysa true döner.
Future<bool> showPackSheet(BuildContext context, DesignPack pack) async =>
    await showModalBottomSheet<bool>(context: context, isScrollControlled: true, showDragHandle: true, builder: (_) => _PackSheet(pack)) ?? false;

class _PackSheet extends StatelessWidget {
  const _PackSheet(this.pack);
  final DesignPack pack;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = AppScope.of(context);
    final cs = Theme.of(context).colorScheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(designName(pack.id, Localizations.localeOf(context).languageCode), style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            for (final b in [l.packBenefitDesigns(pack.designs.length), l.packBenefitText, l.packBenefitPro])
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.check_circle_outline, size: 18, color: cs.secondary),
                    const SizedBox(width: 8),
                    Expanded(child: Text(b)),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            if (app.canPurchaseHere) Text(l.paywallOneTime, style: Theme.of(context).textTheme.bodySmall) else NoticeBox(text: l.packNoStore),
            PurchaseBox(productId: pack.productId, buyLabel: l.packBuy, owned: (app) => app.ownsPack(pack), onOwned: () => Navigator.of(context).pop(true)),
            const SizedBox(height: 8),
            TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l.notNow)),
          ],
        ),
      ),
    );
  }
}
