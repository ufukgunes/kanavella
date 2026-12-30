import 'package:material_ui/material_ui.dart';

import '../../adapters/purchase/fake_gateway.dart';
import '../../app/app_controller.dart';
import '../../app/scope.dart';
import '../../domain/access.dart';
import '../../domain/project.dart';
import '../../l10n/gen/app_localizations.dart';
import 'common.dart';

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

class _PaywallSheet extends StatefulWidget {
  const _PaywallSheet({required this.reasons, required this.offerFitToFree, this.archiveCandidate});
  final List<ProReason> reasons;
  final bool offerFitToFree;
  final Project? archiveCandidate;
  @override
  State<_PaywallSheet> createState() => _PaywallSheetState();
}

class _PaywallSheetState extends State<_PaywallSheet> {
  bool _busy = false;
  bool _closed = false;

  /// Alt bildirim bu sayfanın arkasında kalır; sonuç ödeme ekranının içinde de yazılır.
  PurchaseNotice? _notice;
  AppController? _app;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final app = AppScope.read(context);
    if (_app == app) return;
    _app?.purchaseNotice.removeListener(_onNotice);
    _app = app..purchaseNotice.addListener(_onNotice);
  }

  void _onNotice() {
    final n = _app?.purchaseNotice.value;
    if (n != null && mounted) setState(() => _notice = n);
  }

  /// Sayfa tek kez kapanır. Kapanış animasyonu sürerken gelen ikinci bir kapatma alttaki ekranı da kapatırdı.
  void _closePurchased() {
    if (_closed || !mounted) return;
    _closed = true;
    Navigator.of(context).pop(PaywallChoice.purchased);
  }

  @override
  void dispose() {
    _app?.purchaseNotice.removeListener(_onNotice);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = AppScope.of(context);
    final notice = _notice;
    if (app.isPro && !_busy && !_closed) WidgetsBinding.instance.addPostFrameCallback((_) => _closePurchased());
    final fake = app.fakeGateway;
    final price = app.product?.price ?? '—';
    final cs = Theme.of(context).colorScheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.paywallTitle, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            for (final r in widget.reasons.toSet())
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
            if (fake != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  border: Border.all(color: cs.error),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.testStoreLabel,
                      style: TextStyle(color: cs.error, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Text(l.testOutcome),
                    Wrap(
                      spacing: 6,
                      children: [
                        for (final o in FakeOutcome.values)
                          ChoiceChip(label: Text(o.name), selected: fake.nextOutcome == o, onSelected: (_) => setState(() => fake.nextOutcome = o)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            if (notice != null) ...[
              const SizedBox(height: 12),
              Semantics(
                liveRegion: true,
                child: NoticeBox(
                  text: purchaseNoticeText(l, notice),
                  warning: notice != PurchaseNotice.success && notice != PurchaseNotice.pending && notice != PurchaseNotice.cancelled,
                ),
              ),
            ],
            const SizedBox(height: 16),
            if (app.canPurchaseHere) ...[
              FilledButton.icon(
                icon: _busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.star_outline),
                label: Text(l.buyPro(fake != null ? '${l.testLabel} $price' : price)),
                onPressed: _busy
                    ? null
                    : () async {
                        setState(() {
                          _busy = true;
                          _notice = null;
                        });
                        await app.buyPro();
                        await Future<void>.delayed(const Duration(milliseconds: 1200));
                        if (!mounted) return;
                        setState(() => _busy = false);
                        if (app.isPro) _closePurchased();
                      },
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: _busy
                    ? null
                    : () async {
                        setState(() {
                          _busy = true;
                          _notice = null;
                        });
                        await app.restorePurchases();
                        if (!mounted) return;
                        setState(() => _busy = false);
                        if (app.isPro) _closePurchased();
                      },
                child: Text(l.restorePurchases),
              ),
            ],
            if (widget.offerFitToFree) ...[
              const SizedBox(height: 8),
              OutlinedButton(onPressed: () => Navigator.of(context).pop(PaywallChoice.fitToFree), child: Text(l.fitToFree)),
            ],
            if (widget.archiveCandidate != null) ...[
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => Navigator.of(context).pop(PaywallChoice.archiveOther),
                child: Text(l.archiveAndContinue(widget.archiveCandidate!.name)),
              ),
            ],
            const SizedBox(height: 8),
            TextButton(onPressed: () => Navigator.of(context).pop(PaywallChoice.dismissed), child: Text(l.notNow)),
          ],
        ),
      ),
    );
  }
}
