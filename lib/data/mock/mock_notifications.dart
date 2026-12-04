import '../../models/app_notification.dart';

/// Unrelated stock and receiving fixtures from Figma `01 Common · 04`.
const List<AppNotification> mockNotifications = <AppNotification>[
  AppNotification(
    id: 'n4',
    title: 'Batch nearing expiry',
    body: 'Panadol Advance · PND-2608 · Exp 31 Aug 2028',
    timeLabel: '08:30 · Stock alert',
    read: true,
  ),
  AppNotification(
    id: 'n5',
    title: 'Receiving complete',
    body: 'IN-261104-18 · 3 SKUs · 900 / 900 packs counted',
    timeLabel: '08:40 · Warehouse update',
    read: true,
  ),
];
