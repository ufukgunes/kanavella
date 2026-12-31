import 'dart:async';

import '../../domain/entitlement.dart';

/// Mağaza ürünü (yerelleştirilmiş fiyat mağazadan gelir).
class StoreProduct {
  const StoreProduct({required this.id, required this.title, required this.price, required this.isTest});
  final String id;
  final String title;
  final String price;
  final bool isTest;
}

enum GatewayStatus { available, unavailable, notConfigured }

/// Satın alma sağlayıcısı arayüzü. Test sağlayıcısı canlı derlemeye dahil edilmez.
abstract class PurchaseGateway {
  bool get isTest;
  Stream<PurchaseEvent> get events;
  Future<GatewayStatus> status();

  /// Mağazada tanımlı ürünler; tanımlı olmayan ürün listede yoktur.
  Future<List<StoreProduct>> loadProducts();
  Future<void> buy(String productId);
  Future<void> restore();
  void dispose();
}

/// Web ve mağaza olmayan ortamlar için: satın alma yok, Pro önizleme var.
class UnavailableGateway implements PurchaseGateway {
  final _c = StreamController<PurchaseEvent>.broadcast();
  @override
  bool get isTest => false;
  @override
  Stream<PurchaseEvent> get events => _c.stream;
  @override
  Future<GatewayStatus> status() async => GatewayStatus.unavailable;
  @override
  Future<List<StoreProduct>> loadProducts() async => const [];
  @override
  Future<void> buy(String productId) async {}
  @override
  Future<void> restore() async {}
  @override
  void dispose() => _c.close();
}
