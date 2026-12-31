import 'package:material_ui/material_ui.dart';

import '../../adapters/purchase/fake_gateway.dart';
import '../../app/app_controller.dart';
import '../../app/scope.dart';
import 'common.dart';

/// Ödeme pencerelerinin ortak bölümü: satın al, geri yükle, sonuç bildirimi ve (yalnız test sağlayıcısında)
/// test sonucu seçimi. Satın alma yapılamayan ortamda (web) boştur.
class PurchaseBox extends StatefulWidget {
  const PurchaseBox({super.key, required this.productId, required this.buyLabel, required this.owned, required this.onOwned});
  final String productId;
  final String Function(String price) buyLabel;
  final bool Function(AppController app) owned;

  /// Yetki açılınca bir kez çağrılır (satın alma, geri yükleme veya geciken ödeme).
  final VoidCallback onOwned;

  @override
  State<PurchaseBox> createState() => _PurchaseBoxState();
}

class _PurchaseBoxState extends State<PurchaseBox> {
  bool _busy = false;
  bool _done = false;

  /// Alt bildirim pencerenin arkasında kalır; sonuç pencerenin içinde de yazılır.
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

  /// Pencere tek kez kapanır. Kapanış canlandırması sürerken gelen ikinci bir kapatma alttaki ekranı da kapatırdı.
  void _finish() {
    if (_done || !mounted) return;
    _done = true;
    widget.onOwned();
  }

  @override
  void dispose() {
    _app?.purchaseNotice.removeListener(_onNotice);
    super.dispose();
  }

  Future<void> _run(Future<void> Function(AppController app) action, {Duration settle = Duration.zero}) async {
    final app = AppScope.read(context);
    setState(() {
      _busy = true;
      _notice = null;
    });
    await action(app);
    await Future<void>.delayed(settle);
    if (!mounted) return;
    setState(() => _busy = false);
    if (widget.owned(app)) _finish();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = AppScope.of(context);
    if (!app.canPurchaseHere) return const SizedBox.shrink();
    if (widget.owned(app) && !_busy && !_done) WidgetsBinding.instance.addPostFrameCallback((_) => _finish());
    final cs = Theme.of(context).colorScheme;
    final fake = app.fakeGateway, notice = _notice;
    final price = app.products[widget.productId]?.price ?? '—';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
              warning: switch (notice) {
                PurchaseNotice.success ||
                PurchaseNotice.packSuccess ||
                PurchaseNotice.pending ||
                PurchaseNotice.cancelled ||
                PurchaseNotice.restoredSame => false,
                _ => true,
              },
            ),
          ),
        ],
        const SizedBox(height: 16),
        FilledButton.icon(
          icon: _busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.star_outline),
          label: Text(widget.buyLabel(fake != null ? '${l.testLabel} $price' : price)),
          onPressed: _busy ? null : () => _run((app) => app.buy(widget.productId), settle: const Duration(milliseconds: 1200)),
        ),
        const SizedBox(height: 8),
        OutlinedButton(onPressed: _busy ? null : () => _run((app) => app.restorePurchases()), child: Text(l.restorePurchases)),
      ],
    );
  }
}
