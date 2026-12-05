import 'package:bershama_mobile/data/repositories/medicine_repository.dart';
import 'package:bershama_mobile/data/repositories/order_repository.dart';
import 'package:bershama_mobile/models/order_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('MedicineRepository serves non-empty mock catalog offline', () async {
    final repo = MedicineRepository();
    final all = await repo.fetchAll();
    expect(all, isNotEmpty);
    final first = all.first;
    expect(first.name, isNotEmpty);
    expect(first.unitPriceEgp, greaterThan(0));
  });

  test('MedicineRepository in-memory search filters by name/SKU', () async {
    final repo = MedicineRepository();
    final res = await repo.search('Panadol');
    expect(res, isNotEmpty);
    expect(
      res.every(
        (m) =>
            m.name.toLowerCase().contains('panadol') ||
            m.sku.toLowerCase().contains('panadol'),
      ),
      isTrue,
    );
    expect(await repo.search('zzz-no-match'), isEmpty);
  });

  test('OrderRepository serves the shared order #BS-261104-0842', () async {
    final repo = OrderRepository();
    final all = await repo.fetchAll();
    expect(all, isNotEmpty);
    final order = await repo.fetchById('#BS-261104-0842');
    expect(order, isNotNull);
    expect(order!.totalEgp, 4050);
    expect(order.status, OrderStatus.confirmed);
    expect(order.lifecycle, OrderLifecycle.submitted);
  });
}
