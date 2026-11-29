import 'package:flutter/foundation.dart';

import '../models/medicine.dart';

/// Cart state (screen 09). In-memory only; no DB. Quantity min 1; totals EGP.
class CartNotifier extends ChangeNotifier {
  final Map<String, CartEntry> _entries = <String, CartEntry>{};

  int get lineCount => _entries.length;
  int get totalPacks => _entries.values.fold(0, (s, e) => s + e.packs);
  num get totalEgp => _entries.values.fold(0, (s, e) => s + e.subtotal);
  bool get isEmpty => _entries.isEmpty;
  List<CartEntry> get entries => List<CartEntry>.unmodifiable(_entries.values);

  int packsFor(String medicineId) => _entries[medicineId]?.packs ?? 0;

  /// Add `packs` (min 1). Returns nothing; UI shows SnackBar.
  void add(Medicine medicine, {int packs = 1}) {
    final existing = _entries[medicine.id];
    _entries[medicine.id] = CartEntry(
      medicine: medicine,
      packs: (existing?.packs ?? 0) + (packs < 1 ? 1 : packs),
    );
    notifyListeners();
  }

  /// Set exact quantity; `<=0` removes the line. Min quantity for a kept line
  /// is 1.
  void setPacks(String medicineId, int packs) {
    if (packs <= 0) {
      _entries.remove(medicineId);
    } else if (_entries.containsKey(medicineId)) {
      _entries[medicineId] = _entries[medicineId]!.copyWith(packs: packs);
    }
    notifyListeners();
  }

  void remove(String medicineId) {
    _entries.remove(medicineId);
    notifyListeners();
  }

  void clear() {
    if (_entries.isEmpty) return;
    _entries.clear();
    notifyListeners();
  }
}

class CartEntry {
  const CartEntry({required this.medicine, required this.packs});
  final Medicine medicine;
  final int packs;
  num get subtotal => medicine.unitPriceEgp * packs;
  CartEntry copyWith({int? packs}) =>
      CartEntry(medicine: medicine, packs: packs ?? this.packs);
}
