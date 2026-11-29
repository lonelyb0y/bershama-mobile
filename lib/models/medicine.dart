/// Medicine model (T4). Card order: photo → name → dosage → availability →
/// EGP unit price. Prices in EGP; stock quantities exclude reserved.
class Medicine {
  const Medicine({
    required this.id,
    required this.name,
    required this.dosage,
    required this.sku,
    required this.unitPriceEgp,
    required this.availablePacks,
    this.reservedPacks = 0,
    this.earliestExpiry = '',
    this.bin = '',
    this.photoAsset = '',
    this.lot = '',
    this.packLabel = '24 tablets',
    this.fefoEligible = true,
  });

  final String id;
  final String name;
  final String dosage;
  final String sku;
  final num unitPriceEgp;
  final int availablePacks;
  final int reservedPacks;
  final String earliestExpiry;
  final String bin;
  final String photoAsset;
  final String lot;
  final String packLabel;
  final bool fefoEligible;
}
