/// Kalıcı Pro ürün kimliği (yer tutucu; mağaza kaydı yok).
const String kProProductId = 'kanavella_pro_lifetime';

enum PurchaseEventKind { purchased, restored, pending, failed, cancelled, refunded }

class PurchaseEvent {
  const PurchaseEvent({required this.kind, required this.productId, this.transactionId, this.isTest = false, this.message});
  final PurchaseEventKind kind;
  final String productId;
  final String? transactionId;
  final bool isTest;
  final String? message;
}

/// Bir ürünün (Pro veya bir tasarım paketi) yerel yetkisi. Çevrimdışıyken güvenilir son yerel yetki uygulanır.
class Entitlement {
  const Entitlement({this.owned = false, this.test = false, this.pending = false, this.transactions = const {}, this.updatedAt});

  final bool owned;

  /// Test sağlayıcısından gelen yetki (canlı derlemede kabul edilmez).
  final bool test;
  final bool pending;
  final Set<String> transactions;
  final DateTime? updatedAt;

  static const none = Entitlement();

  Map<String, Object?> toJson() => {
    'owned': owned,
    'test': test,
    'pending': pending,
    'transactions': transactions.toList()..sort(),
    'updatedAt': updatedAt?.toIso8601String(),
  };

  static Entitlement fromJson(Map<String, Object?>? j) {
    if (j == null) return none;
    return Entitlement(
      owned: j['owned'] == true || j['pro'] == true, // eski kayıt
      test: j['test'] == true,
      pending: j['pending'] == true,
      transactions: {for (final t in (j['transactions'] as List? ?? const [])) t as String},
      updatedAt: j['updatedAt'] == null ? null : DateTime.tryParse(j['updatedAt'] as String),
    );
  }
}

class EntitlementChange {
  const EntitlementChange(this.next, {required this.changed, this.duplicate = false});
  final Entitlement next;
  final bool changed;

  /// Aynı işlem bildirimi ikinci kez geldi: mükerrer hak oluşmaz.
  final bool duplicate;
}

/// Satın alma olayını yetkiye uygular. Saf fonksiyon: başarılı, bekleyen, başarısız,
/// yinelenen bildirim ve iade durumları burada test edilir. [productId] dışındaki ürünlerin olayı yok sayılır.
EntitlementChange applyPurchaseEvent(Entitlement cur, PurchaseEvent e, {required bool acceptTest, String productId = kProProductId, DateTime? now}) {
  if (e.productId != productId) return EntitlementChange(cur, changed: false);
  if (e.isTest && !acceptTest) return EntitlementChange(cur, changed: false);
  final ts = now ?? DateTime.now().toUtc();
  switch (e.kind) {
    case PurchaseEventKind.purchased:
    case PurchaseEventKind.restored:
      final tx = e.transactionId ?? 'restored';
      if (cur.owned && cur.transactions.contains(tx)) {
        return EntitlementChange(cur, changed: false, duplicate: true);
      }
      return EntitlementChange(Entitlement(owned: true, test: e.isTest, pending: false, transactions: {...cur.transactions, tx}, updatedAt: ts), changed: true);
    case PurchaseEventKind.pending:
      if (cur.pending) return EntitlementChange(cur, changed: false);
      return EntitlementChange(Entitlement(owned: cur.owned, test: cur.test, pending: true, transactions: cur.transactions, updatedAt: ts), changed: true);
    case PurchaseEventKind.failed:
    case PurchaseEventKind.cancelled:
      // İptalde çalışma korunur; mevcut hak değişmez.
      if (!cur.pending) return EntitlementChange(cur, changed: false);
      return EntitlementChange(Entitlement(owned: cur.owned, test: cur.test, pending: false, transactions: cur.transactions, updatedAt: ts), changed: true);
    case PurchaseEventKind.refunded:
      final remaining = {...cur.transactions}..remove(e.transactionId);
      final still = e.transactionId != null && remaining.isNotEmpty;
      return EntitlementChange(
        Entitlement(owned: still, test: cur.test && still, pending: false, transactions: remaining, updatedAt: ts),
        changed: cur.owned != still || remaining.length != cur.transactions.length,
      );
  }
}
