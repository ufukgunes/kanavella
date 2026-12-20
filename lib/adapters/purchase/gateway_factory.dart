import 'package:flutter/foundation.dart';

import 'fake_gateway.dart';
import 'purchase_gateway.dart';
import 'store_gateway.dart';

/// Canlı (release) derlemede test sağlayıcısı kullanılmaz; `kReleaseMode` sabit olduğu
/// için sahte sağlayıcı ağaç sallamada derlemeden düşer.
PurchaseGateway createPurchaseGateway() {
  if (kIsWeb) return UnavailableGateway();
  if (kReleaseMode) return StorePurchaseGateway();
  return FakePurchaseGateway();
}

const bool kAcceptTestPurchases = !kReleaseMode;
