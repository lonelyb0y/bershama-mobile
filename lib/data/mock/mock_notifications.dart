import '../../models/app_notification.dart';

/// Static dummy notifications (screen 04).
const List<AppNotification> mockNotifications = <AppNotification>[
  AppNotification(
    id: 'n1',
    title: 'Order delivered',
    body: '#BS-261104-0842 delivered · 12:08',
    timeLabel: 'Now',
  ),
  AppNotification(
    id: 'n2',
    title: 'Dispatch assigned',
    body: 'SH-1104-27 → CE-04 · CAI-214',
    timeLabel: '10 min',
  ),
  AppNotification(
    id: 'n3',
    title: 'Batch nearing expiry',
    body: 'Panadol Advance lot A123 · exp 31 Aug 2028',
    timeLabel: '1 h',
  ),
  AppNotification(
    id: 'n4',
    title: 'Receiving complete',
    body: 'IN-261104-18 · 900 packs received',
    timeLabel: '2 h',
  ),
  AppNotification(
    id: 'n5',
    title: 'Problem reported',
    body: '#BS-261103-1199 needs attention',
    timeLabel: 'Yesterday',
    read: true,
  ),
];
