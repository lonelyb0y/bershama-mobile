import 'package:bershama_mobile/models/order.dart';
import 'package:bershama_mobile/models/order_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Order holds identity, status and totals', () {
    const o = Order(
      id: '#BS-261104-0842',
      status: OrderStatus.inTransit,
      totalEgp: 4050,
      itemCount: 3,
      packCount: 45,
    );
    expect(o.id, '#BS-261104-0842');
    expect(o.status, OrderStatus.inTransit);
    expect(o.totalEgp, 4050);
    expect(
      o.copyWith(status: OrderStatus.delivered).status,
      OrderStatus.delivered,
    );
  });

  test(
    'order lifecycle includes delivery and problem reporting as outcomes',
    () {
      expect(OrderLifecycle.values.map((e) => e.name).toList(), [
        'submitted',
        'prepared',
        'dispatched',
         'delivered',
         'problemReported',
      ]);
    },
  );
}
