import 'dart:async';

import 'package:in_app_purchase/in_app_purchase.dart';

import '../../designs/catalog.dart';
import '../../domain/entitlement.dart';
import 'purchase_gateway.dart';

/// Gerçek mağaza sağlayıcısı (Google Play / App Store). Hiçbir ürün mağazada
/// tanımlanmadıysa [GatewayStatus.notConfigured] döner. Gerçek satın alma yalnız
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
  final _products = <String, ProductDetails>{};

  /// Android iptal ve hata bildirimini ürün kimliği boş gönderir; olay son başlatılan satın almaya yazılır.
  String _buying = '';

  @override
  bool get isTest => false;

  @override
  Stream<PurchaseEvent> get events => _c.stream;

  @override
  Future<GatewayStatus> status() async {
    if (!await _iap.isAvailable()) return GatewayStatus.unavailable;
    return (await loadProducts()).isEmpty ? GatewayStatus.notConfigured : GatewayStatus.available;
  }

  @override
  Future<List<StoreProduct>> loadProducts() async {
    if (_products.isEmpty) {
      final r = await _iap.queryProductDetails(kStoreProductIds);
      for (final p in r.productDetails) {
        _products[p.id] = p;
      }
    }
    return [for (final p in _products.values) StoreProduct(id: p.id, title: p.title, price: p.price, isTest: false)];
  }

  @override
  Future<void> buy(String productId) async {
    final p = _products[productId];
    if (p == null) return;
    _buying = productId;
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
      _c.add(PurchaseEvent(kind: kind, productId: d.productID.isEmpty ? _buying : d.productID, transactionId: d.purchaseID, message: d.error?.message));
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
