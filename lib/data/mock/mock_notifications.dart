import '../../models/app_notification.dart';

/// Static dummy notifications. Verbatim copy from Figma `01 Common · 04`.
const List<AppNotification> mockNotifications = <AppNotification>[
  AppNotification(
    id: 'n1',
    title: 'Your order is on its way',
    body: 'Shipment SH-1104-27 left El Obour hub. Follow its progress to Al Shifa Pharmacy.',
    timeLabel: '11:20 · Order update',
  ),
  AppNotification(
    id: 'n2',
    title: 'Order packed and verified',
    body: '#0842 · 45 packs in 3 cartons',
    timeLabel: '10:05 · Warehouse update',
  ),
  AppNotification(
    id: 'n3',
    title: 'Order confirmed',
    body: '#BS-261104-0842 · EGP 4,050.00 · Cash on delivery',
    timeLabel: '09:15 · Order update',
    read: true,
  ),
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
