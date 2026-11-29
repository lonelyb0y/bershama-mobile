import '../../models/app_notification.dart';
import '../mock/mock_notifications.dart';

/// Notification repository (B.4). Mock; no backend.
class NotificationRepository {
  Future<List<AppNotification>> fetchAll() async =>
      List<AppNotification>.unmodifiable(mockNotifications);
}
