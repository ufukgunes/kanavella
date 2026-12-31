import 'package:material_ui/material_ui.dart';

import '../../app/scope.dart';
import '../../domain/access.dart';
import '../../domain/entitlement.dart';
import '../../domain/project.dart';
import '../../l10n/gen/app_localizations.dart';
import 'common.dart';
import 'purchase_box.dart';

enum PaywallChoice { purchased, fitToFree, archiveOther, dismissed }

String proReasonText(AppLocalizations l, ProReason r) => switch (r) {
  ProReason.size => l.paywallReasonSize(AccessLimits.free.maxAxis),
  ProReason.colors => l.paywallReasonColors(AccessLimits.free.maxColors),
  ProReason.activeProjects => l.paywallReasonProjects,
  ProReason.inventory => l.paywallReasonInventory(AccessLimits.free.maxInventory!),
  ProReason.alternativePalette => l.paywallReasonPalette,
  ProReason.advancedCleanup || ProReason.protectMask => l.paywallReasonCleanup,
  ProReason.pdfExtras || ProReason.shoppingCsv => l.paywallReasonPdf,
  ProReason.video => l.paywallReasonVideo,
};

/// Ödeme teklifi. Kullanıcı kendi sonucunu gördükten ve Pro eylemi seçtikten sonra açılır.
/// Ücretsiz sınıra indirip devam etme, geri yükleme ve vazgeçme her zaman görünür.
Future<PaywallChoice> showPaywall(BuildContext context, {required List<ProReason> reasons, bool offerFitToFree = false, Project? archiveCandidate}) async {
  final r = await showModalBottomSheet<PaywallChoice>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _PaywallSheet(reasons: reasons, offerFitToFree: offerFitToFree, archiveCandidate: archiveCandidate),
  );
  return r ?? PaywallChoice.dismissed;
}

class _PaywallSheet extends StatelessWidget {
  const _PaywallSheet({required this.reasons, required this.offerFitToFree, this.archiveCandidate});
  final List<ProReason> reasons;
  final bool offerFitToFree;
  final Project? archiveCandidate;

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
            Text(l.paywallTitle, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            for (final r in reasons.toSet())
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.lock_outline, size: 18, color: cs.primary),
                    const SizedBox(width: 8),
                    Expanded(child: Text(proReasonText(l, r))),
                  ],
                ),
              ),
            const Divider(height: 24),
            for (final b in [l.benefitSize, l.benefitColors, l.benefitUnlimited, l.benefitPalettes, l.benefitCleanup, l.benefitPdf, l.benefitVideo])
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Icon(Icons.check_circle_outline, size: 18, color: cs.secondary),
                    const SizedBox(width: 8),
                    Expanded(child: Text(b)),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            if (app.canPurchaseHere) Text(l.paywallOneTime, style: Theme.of(context).textTheme.bodySmall) else NoticeBox(text: l.paywallNoStore),
            PurchaseBox(
              productId: kProProductId,
              buyLabel: l.buyPro,
              owned: (app) => app.isPro,
              onOwned: () => Navigator.of(context).pop(PaywallChoice.purchased),
            ),
            if (offerFitToFree) ...[
              const SizedBox(height: 8),
              OutlinedButton(onPressed: () => Navigator.of(context).pop(PaywallChoice.fitToFree), child: Text(l.fitToFree)),
            ],
            if (archiveCandidate != null) ...[
              const SizedBox(height: 8),
              OutlinedButton(onPressed: () => Navigator.of(context).pop(PaywallChoice.archiveOther), child: Text(l.archiveAndContinue(archiveCandidate!.name))),
            ],
            const SizedBox(height: 8),
            TextButton(onPressed: () => Navigator.of(context).pop(PaywallChoice.dismissed), child: Text(l.notNow)),
          ],
        ),
      ),
    );
  }
}
