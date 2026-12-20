import 'dart:async';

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
  String? _lastTx;
  bool _pendingOpen = false;

  @override
  bool get isTest => true;

  @override
  Stream<PurchaseEvent> get events => _c.stream;

  @override
  Future<GatewayStatus> status() async => GatewayStatus.available;

  @override
  Future<StoreProduct?> loadProduct() async => const StoreProduct(id: kProProductId, title: 'Kanavella Pro (TEST)', price: 'TEST', isTest: true);

  void _emit(PurchaseEventKind k, {String? tx}) => _c.add(PurchaseEvent(kind: k, productId: kProProductId, transactionId: tx, isTest: true));

  @override
  Future<void> buy() async {
    await Future<void>.delayed(delay);
    switch (nextOutcome) {
      case FakeOutcome.success:
        _lastTx = 'test-${newId()}';
        _emit(PurchaseEventKind.purchased, tx: _lastTx);
      case FakeOutcome.cancel:
        _emit(PurchaseEventKind.cancelled);
      case FakeOutcome.pending:
        _pendingOpen = true;
        _emit(PurchaseEventKind.pending);
        // Bekleyen ödeme sonradan tamamlanır.
        Future<void>.delayed(delay * 4, () {
          if (!_pendingOpen) return;
          _pendingOpen = false;
          _lastTx = 'test-${newId()}';
          _emit(PurchaseEventKind.purchased, tx: _lastTx);
        });
      case FakeOutcome.fail:
        _emit(PurchaseEventKind.failed);
      case FakeOutcome.duplicate:
        _lastTx ??= 'test-${newId()}';
        _emit(PurchaseEventKind.purchased, tx: _lastTx);
        _emit(PurchaseEventKind.purchased, tx: _lastTx);
      case FakeOutcome.refund:
        _emit(PurchaseEventKind.refunded, tx: _lastTx);
    }
  }

  @override
  Future<void> restore() async {
    await Future<void>.delayed(delay);
    if (_lastTx != null) _emit(PurchaseEventKind.restored, tx: _lastTx);
  }

  @override
  void dispose() => _c.close();
}
