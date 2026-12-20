import 'dart:async';

import 'package:in_app_purchase/in_app_purchase.dart';

import '../../domain/entitlement.dart';
import 'purchase_gateway.dart';

/// Gerçek mağaza sağlayıcısı (Google Play / App Store). Ürün kimliği mağazada
/// tanımlanana kadar [GatewayStatus.notConfigured] döner. Gerçek satın alma yalnız
/// kullanıcının kendi eylemiyle başlar.
class StorePurchaseGateway implements PurchaseGateway {
  StorePurchaseGateway() {
    _sub = _iap.purchaseStream.listen(
      _onPurchases,
      onError: (Object e) {
        _c.add(PurchaseEvent(kind: PurchaseEventKind.failed, productId: kProProductId, message: '$e'));
      },
    );
  }

  final InAppPurchase _iap = InAppPurchase.instance;

  // Tek dinleyicili akış: mağaza, önceki oturumdan kalan işlemi uygulama dinlemeye başlamadan
  // bildirebilir. Bu olaylar ilk dinleyiciye kadar bekletilir; yayın akışında kaybolurlardı.
  final _c = StreamController<PurchaseEvent>();
  late final StreamSubscription<List<PurchaseDetails>> _sub;
  ProductDetails? _product;

  @override
  bool get isTest => false;

  @override
  Stream<PurchaseEvent> get events => _c.stream;

  @override
  Future<GatewayStatus> status() async {
    if (!await _iap.isAvailable()) return GatewayStatus.unavailable;
    final p = await loadProduct();
    return p == null ? GatewayStatus.notConfigured : GatewayStatus.available;
  }

  @override
  Future<StoreProduct?> loadProduct() async {
    if (_product == null) {
      final r = await _iap.queryProductDetails({kProProductId});
      if (r.productDetails.isEmpty) return null;
      _product = r.productDetails.first;
    }
    final p = _product!;
    return StoreProduct(id: p.id, title: p.title, price: p.price, isTest: false);
  }

  @override
  Future<void> buy() async {
    final p = _product;
    if (p == null) return;
    await _iap.buyNonConsumable(purchaseParam: PurchaseParam(productDetails: p));
  }

  @override
  Future<void> restore() => _iap.restorePurchases();

  Future<void> _onPurchases(List<PurchaseDetails> list) async {
    for (final d in list) {
      final kind = switch (d.status) {
        PurchaseStatus.pending => PurchaseEventKind.pending,
        PurchaseStatus.purchased => PurchaseEventKind.purchased,
        PurchaseStatus.restored => PurchaseEventKind.restored,
        PurchaseStatus.error => PurchaseEventKind.failed,
        PurchaseStatus.canceled => PurchaseEventKind.cancelled,
      };
      _c.add(PurchaseEvent(kind: kind, productId: d.productID, transactionId: d.purchaseID, message: d.error?.message));
      if (d.pendingCompletePurchase) {
        await _iap.completePurchase(d);
      }
    }
  }

  @override
  void dispose() {
    _sub.cancel();
    _c.close();
  }
}
