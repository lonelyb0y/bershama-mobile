import '../../data/mock/mock_medicines.dart';
import '../../models/medicine.dart';

Medicine? stockMedicine(String? id) {
  for (final medicine in mockMedicines) {
    if (medicine.id == id) return medicine;
  }
  return null;
}

String stockName(Medicine medicine) =>
    '${medicine.name} ${medicine.dosage.split(' · ').first}';

typedef WarehouseBatch = ({
  String lot,
  String bin,
  String expiry,
  int available,
  int reserved,
});

typedef WarehouseAllocation = ({WarehouseBatch batch, int packs});

List<WarehouseBatch> eligibleBatches(Medicine medicine) {
  if (!medicine.fefoEligible || medicine.availablePacks <= 0) return [];
  if (medicine.id == 'PND-500-24') {
    // Second Figma batch; the split adds up to the canonical stock totals.
    return [
      (
        lot: medicine.lot,
        bin: medicine.bin,
        expiry: medicine.earliestExpiry,
        available: medicine.availablePacks - 480,
        reserved: medicine.reservedPacks - 60,
      ),
      (
        lot: 'PND-2609',
        bin: 'A-03-03',
        expiry: '30 Sep 2028',
        available: 480,
        reserved: 60,
      ),
    ];
  }
  return [
    (
      lot: medicine.lot,
      bin: medicine.bin,
      expiry: medicine.earliestExpiry,
      available: medicine.availablePacks,
      reserved: medicine.reservedPacks,
    ),
  ];
}

List<WarehouseAllocation>? fefoPlan(Medicine medicine, int requiredPacks) {
  var remaining = requiredPacks;
  final result = <WarehouseAllocation>[];
  final batches = eligibleBatches(medicine)
    ..sort((a, b) => _expiryDate(a.expiry).compareTo(_expiryDate(b.expiry)));
  for (final batch in batches) {
    if (remaining == 0) break;
    final packs = remaining.clamp(0, batch.available);
    if (packs == 0) continue;
    result.add((batch: batch, packs: packs));
    remaining -= packs;
  }
  return remaining == 0 ? result : null;
}

bool hasExpiryAlert(Medicine medicine) {
  final cutoff = DateTime(2026, 11, 4).add(const Duration(days: 120));
  return eligibleBatches(medicine)
      .any((batch) => !_expiryDate(batch.expiry).isAfter(cutoff));
}

// Month-only fixtures indicate expiry at the end of that month.
DateTime _expiryDate(String label) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final parts = label.split(' ');
  if (parts.length != 2 && parts.length != 3) return DateTime(9999);
  final month = months.indexOf(parts[parts.length - 2]) + 1;
  final year = int.tryParse(parts.last);
  if (month == 0 || year == null) return DateTime(9999);
  final day = parts.length == 3 ? int.tryParse(parts.first) : null;
  return day == null
      ? DateTime(year, month + 1, 0)
      : DateTime(year, month, day);
}
