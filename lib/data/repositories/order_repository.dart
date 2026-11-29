import '../../core/constants/app_constants.dart';
import '../../models/order.dart';
import '../mock/mock_orders.dart';

/// Order repository (B.4). Mock; same order shared across roles.
class OrderRepository {
  Future<List<Order>> fetchAll() async => List<Order>.unmodifiable(mockOrders);

  Future<Order?> fetchById(String id) async {
    for (final o in mockOrders) {
      if (o.id == id) return o;
    }
    return null;
  }

  /// The shared cross-role order `#BS-261104-0842`.
  Future<Order?> fetchSharedOrder() => fetchById(AppConstants.sharedOrderId);
}
