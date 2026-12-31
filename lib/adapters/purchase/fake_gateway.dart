import 'dart:async';

import '../../designs/catalog.dart';
import '../../domain/entitlement.dart';
import '../../domain/ids.dart';
import 'purchase_gateway.dart';

/// Test ödemesinin sonucu. Geliştirme derlemesinde ödeme ekranından seçilir.
enum FakeOutcome { success, cancel, pending, fail, duplicate, refund }

/// TEST etiketli sahte sağlayıcı. Yalnız hata ayıklama/profil derlemelerinde kullanılır.
class FakePurchaseGateway implements PurchaseGateway {
  FakePurchaseGateway({this.delay = const Duration(milliseconds: 600)});

  final Duration delay;
  final _c = StreamController<PurchaseEvent>.broadcast();
  FakeOutcome nextOutcome = FakeOutcome.success;

  /// Ürün başına son işlem; geri yükleme bunları bildirir.
  final _owned = <String, String>{};
  final _pending = <String>{};

  @override
  bool get isTest => true;

  @override
  Stream<PurchaseEvent> get events => _c.stream;

  @override
  Future<GatewayStatus> status() async => GatewayStatus.available;

  @override
  Future<List<StoreProduct>> loadProducts() async => [
    for (final id in kStoreProductIds) StoreProduct(id: id, title: '$id (TEST)', price: 'TEST', isTest: true),
  ];

  void _emit(PurchaseEventKind k, String product, {String? tx}) => _c.add(PurchaseEvent(kind: k, productId: product, transactionId: tx, isTest: true));

  @override
  Future<void> buy(String productId) async {
    await Future<void>.delayed(delay);
    switch (nextOutcome) {
      case FakeOutcome.success:
        _emit(PurchaseEventKind.purchased, productId, tx: _owned[productId] = 'test-${newId()}');
      case FakeOutcome.cancel:
        _emit(PurchaseEventKind.cancelled, productId);
      case FakeOutcome.pending:
        _pending.add(productId);
        _emit(PurchaseEventKind.pending, productId);
        // Bekleyen ödeme sonradan tamamlanır.
        Future<void>.delayed(delay * 4, () {
          if (_pending.remove(productId)) _emit(PurchaseEventKind.purchased, productId, tx: _owned[productId] = 'test-${newId()}');
        });
      case FakeOutcome.fail:
        _emit(PurchaseEventKind.failed, productId);
      case FakeOutcome.duplicate:
        final tx = _owned[productId] ??= 'test-${newId()}';
        _emit(PurchaseEventKind.purchased, productId, tx: tx);
        _emit(PurchaseEventKind.purchased, productId, tx: tx);
      case FakeOutcome.refund:
        _emit(PurchaseEventKind.refunded, productId, tx: _owned.remove(productId));
    }
  }

  @override
  Future<void> restore() async {
    await Future<void>.delayed(delay);
    for (final e in _owned.entries.toList()) {
      _emit(PurchaseEventKind.restored, e.key, tx: e.value);
    }
  }

  @override
  void dispose() => _c.close();
}
