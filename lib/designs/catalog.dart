import '../domain/entitlement.dart';
import 'baby.dart';
import 'design.dart';
import 'flowers.dart';
import 'folk.dart';
import 'pets.dart';
import 'wedding.dart';

/// Tek seferlik satılan tasarım paketi. Pro'dan bağımsızdır: Pro paketleri açmaz, paket Pro'yu açmaz.
class DesignPack {
  const DesignPack(this.id, this.designs);

  final String id;
  final List<Design> designs;

  /// Mağazadaki ürün kimliği (yer tutucu; mağaza kaydı yok).
  String get productId => 'kanavella_pack_$id';

  /// Satın almadan kullanılabilen tasarım.
  Design get sample => designs.first;
}

final designPacks = <DesignPack>[
  DesignPack('pets', petDesigns),
  DesignPack('baby', babyDesigns),
  DesignPack('wedding', weddingDesigns),
  DesignPack('flowers', flowerDesigns),
  DesignPack('folk', folkDesigns),
];

/// Mağazada tanımlanması gereken bütün ürünler.
final Set<String> kStoreProductIds = {kProProductId, for (final p in designPacks) p.productId};
