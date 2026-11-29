/// Notification model (screen 04). Mock only.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.timeLabel,
    this.read = false,
  });

  final String id;
  final String title;
  final String body;
  final String timeLabel;
  final bool read;

  AppNotification copyWith({bool? read}) => AppNotification(
        id: id,
        title: title,
        body: body,
        timeLabel: timeLabel,
        read: read ?? this.read,
      );
}
