import '../../models/medicine.dart';
import '../mock/mock_medicines.dart';

/// Data/repository layer (B.4). Serves mock data; swap impl for APIs later
/// without rewriting UI. No `http`/`dio`/Firebase/database. Async API.
class MedicineRepository {
  /// All medicines in the mock catalog.
  Future<List<Medicine>> fetchAll() async =>
      List<Medicine>.unmodifiable(mockMedicines);

  Future<Medicine?> fetchById(String id) async {
    for (final m in mockMedicines) {
      if (m.id == id || m.sku == id) return m;
    }
    return null;
  }

  /// In-memory search over name + SKU (+ dosage). Empty query → all.
  /// No backend; lists still built dynamically. (Board-08 "filtering future"
  /// reconciled: UI-only in-memory filter, nothing persisted.)
  Future<List<Medicine>> search(String query) async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return fetchAll();
    return mockMedicines
        .where(
          (m) =>
              m.name.toLowerCase().contains(q) ||
              m.sku.toLowerCase().contains(q) ||
              m.dosage.toLowerCase().contains(q),
        )
        .toList(growable: false);
  }
}
