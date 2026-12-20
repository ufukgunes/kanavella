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

/// Yerel yetki durumu. Çevrimdışıyken güvenilir son yerel yetki uygulanır.
class Entitlement {
  const Entitlement({this.pro = false, this.test = false, this.pending = false, this.transactions = const {}, this.updatedAt});

  final bool pro;

  /// Test sağlayıcısından gelen yetki (canlı derlemede kabul edilmez).
  final bool test;
  final bool pending;
  final Set<String> transactions;
  final DateTime? updatedAt;

  static const none = Entitlement();

  Map<String, Object?> toJson() => {
    'pro': pro,
    'test': test,
    'pending': pending,
    'transactions': transactions.toList()..sort(),
    'updatedAt': updatedAt?.toIso8601String(),
  };

  static Entitlement fromJson(Map<String, Object?>? j) {
    if (j == null) return none;
    return Entitlement(
      pro: j['pro'] == true,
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
/// yinelenen bildirim ve iade durumları burada test edilir.
EntitlementChange applyPurchaseEvent(Entitlement cur, PurchaseEvent e, {required bool acceptTest, DateTime? now}) {
  if (e.productId != kProProductId) return EntitlementChange(cur, changed: false);
  if (e.isTest && !acceptTest) return EntitlementChange(cur, changed: false);
  final ts = now ?? DateTime.now().toUtc();
  switch (e.kind) {
    case PurchaseEventKind.purchased:
    case PurchaseEventKind.restored:
      final tx = e.transactionId ?? 'restored';
      if (cur.pro && cur.transactions.contains(tx)) {
        return EntitlementChange(cur, changed: false, duplicate: true);
      }
      return EntitlementChange(Entitlement(pro: true, test: e.isTest, pending: false, transactions: {...cur.transactions, tx}, updatedAt: ts), changed: true);
    case PurchaseEventKind.pending:
      if (cur.pending) return EntitlementChange(cur, changed: false);
      return EntitlementChange(Entitlement(pro: cur.pro, test: cur.test, pending: true, transactions: cur.transactions, updatedAt: ts), changed: true);
    case PurchaseEventKind.failed:
    case PurchaseEventKind.cancelled:
      // İptalde çalışma korunur; mevcut hak değişmez.
      if (!cur.pending) return EntitlementChange(cur, changed: false);
      return EntitlementChange(Entitlement(pro: cur.pro, test: cur.test, pending: false, transactions: cur.transactions, updatedAt: ts), changed: true);
    case PurchaseEventKind.refunded:
      final remaining = {...cur.transactions}..remove(e.transactionId);
      final stillPro = e.transactionId != null && remaining.isNotEmpty;
      return EntitlementChange(
        Entitlement(pro: stillPro, test: cur.test && stillPro, pending: false, transactions: remaining, updatedAt: ts),
        changed: cur.pro != stillPro || remaining.length != cur.transactions.length,
      );
  }
}
