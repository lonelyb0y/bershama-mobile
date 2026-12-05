import '../../core/constants/app_constants.dart';
import '../../models/app_notification.dart';
import '../../models/order.dart';
import '../../models/order_status.dart';
import '../mock/mock_notifications.dart';

/// Projects the shared order's current timeline alongside offline fixtures.
class NotificationRepository {
  const NotificationRepository();

  Future<List<AppNotification>> fetchAll({Order? sharedOrder}) async =>
      noticesFor(sharedOrder);

  List<AppNotification> noticesFor(Order? sharedOrder) {
    if (sharedOrder == null) return mockNotifications;
    final order = sharedOrder;
    final released = switch (order.lifecycle) {
      OrderLifecycle.dispatched ||
      OrderLifecycle.delivered ||
      OrderLifecycle.problemReported => true,
      _ => false,
    };
    final cartonLabel = order.cartons == 1 ? 'carton' : 'cartons';
    final packLabel = order.packCount == 1 ? 'pack' : 'packs';
    return List<AppNotification>.unmodifiable([
      if (order.lifecycle == OrderLifecycle.delivered)
        AppNotification(
          id: 'order-delivered',
          title: 'Order delivered',
          body: '${order.id} · ${order.pharmacyName}',
          timeLabel: 'Order update',
        ),
      if (order.lifecycle == OrderLifecycle.problemReported)
        AppNotification(
          id: 'order-problem',
          title: 'Delivery problem reported',
          body: '${order.id} · ${order.pharmacyName}',
          timeLabel: 'Order update',
        ),
      if (released)
        AppNotification(
          id: 'n1',
          title: 'Your order is on its way',
          body:
              'Shipment ${AppConstants.sharedShipmentId} left El Obour hub. '
              'Follow its progress to ${order.pharmacyName}.',
          timeLabel: '11:20 · Order update',
        ),
      if (order.lifecycle != OrderLifecycle.submitted)
        AppNotification(
          id: 'n2',
          title: 'Order packed and verified',
          body:
              '#${order.id.split('-').last} · ${order.packCount} $packLabel '
              'in ${order.cartons} $cartonLabel',
          timeLabel: '10:05 · Warehouse update',
        ),
      AppNotification(
        id: 'n3',
        title: 'Order confirmed',
        body:
            '${order.id} · ${AppConstants.formatEgp(order.totalEgp)}'
            '${order.cod ? ' · Cash on delivery' : ''}',
        timeLabel: '09:15 · Order update',
        read: true,
      ),
      ...mockNotifications,
    ]);
  }
}
