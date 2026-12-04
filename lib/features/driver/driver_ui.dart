import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_bottom_nav.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_snack_bar.dart';
import '../../core/widgets/figma_screen_scaffold.dart';
import '../../data/repositories/order_repository.dart';
import '../../models/order.dart';
import '../../models/order_status.dart';

const driverEyebrow = 'DRIVER · DEMO WORKSPACE';
const driverAddress = '18 Abbas El Akkad St, Nasr City';
const driverNextStop = 'Seif Care Pharmacy';
const driverNextAddress = '22 Mostafa El Nahas St';
const driverReceiptId = 'POD-261104-0842';
const driverWaiting = 'Awaiting route release';
const driverWaitingDetail = 'Dispatch must release this route before delivery.';
const driverPreviousCash = 2180;

String driverNextAddressLabel(bool sampleForecast) =>
    '$driverNextAddress${sampleForecast ? ' · ETA 12:40' : ''}';

Order? driverOrder(OrderRepository repository, String? id) =>
    id == AppConstants.sharedOrderId
    ? repository.byId(AppConstants.sharedOrderId)
    : null;

String driverSeals(Order order) =>
    order.cartons == 1 ? 'B2701' : 'B2701–B${2700 + order.cartons}';

void openDriverOrder(BuildContext context, String route, String id) {
  if (ModalRoute.of(context)?.isCurrent != true) return;
  Navigator.of(context).pushNamed(route, arguments: AppRoutes.orderArgs(id));
}

const _driverFlow = {
  AppRoutes.currentStop,
  AppRoutes.deliveryDetails,
  AppRoutes.proofOfDelivery,
  AppRoutes.completedReceipt,
};

// Retain the dashboard (and any external entry), not an old copy of 26–30.
void openDriverRoute(BuildContext context) {
  if (ModalRoute.of(context)?.isCurrent != true) return;
  Navigator.of(context).pushNamedAndRemoveUntil(
    AppRoutes.assignedRoute,
    (route) =>
        route.settings.name != AppRoutes.assignedRoute &&
        !_driverFlow.contains(route.settings.name),
  );
}

void openRecordedReceipt(BuildContext context, String id) {
  Navigator.of(context).pushNamedAndRemoveUntil(
    AppRoutes.completedReceipt,
    (route) => !_driverFlow.contains(route.settings.name),
    arguments: AppRoutes.orderArgs(id),
  );
}

class DriverNavigation extends StatelessWidget {
  const DriverNavigation({super.key, required this.index});

  final int index;

  @override
  Widget build(BuildContext context) => AppBottomNav(
    currentIndex: index,
    items: const [
      AppNavItem(icon: Icons.today_outlined, label: 'Today'),
      AppNavItem(icon: Icons.route_outlined, label: 'Route'),
      AppNavItem(icon: Icons.inventory_2_outlined, label: 'History'),
      AppNavItem(icon: Icons.person_outline, label: 'Account'),
    ],
    onTap: (target) {
      if (target == index || ModalRoute.of(context)?.isCurrent != true) return;
      final nav = Navigator.of(context);
      switch (target) {
        case 0:
          nav.pushNamedAndRemoveUntil(AppRoutes.driverDashboard, (route) {
            final name = route.settings.name;
            return name != AppRoutes.driverDashboard &&
                name != AppRoutes.assignedRoute &&
                !_driverFlow.contains(name);
          });
        case 1:
          openDriverRoute(context);
        case 2:
          openDriverOrder(
            context,
            AppRoutes.completedReceipt,
            AppConstants.sharedOrderId,
          );
        case 3:
          nav.pushNamed(AppRoutes.account);
      }
    },
  );
}

class DriverPage extends StatelessWidget {
  const DriverPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
    this.action,
    this.tab,
    this.notifications = false,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;
  final Widget? action;
  final int? tab;
  final bool notifications;

  @override
  Widget build(BuildContext context) {
    final action = this.action;
    final tab = this.tab;
    return FigmaScreenScaffold(
      eyebrow: driverEyebrow,
      title: title,
      subtitle: subtitle,
      showBack: true,
      showNotifications: notifications,
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenInset),
        children: children,
      ),
      bottomNavigationBar: action == null && tab == null
          ? null
          : ColoredBox(
              color: Theme.of(context).colorScheme.surface,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (action != null)
                    SafeArea(
                      top: false,
                      bottom: tab == null,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.screenInset,
                          vertical: AppSpacing.sm,
                        ),
                        child: SizedBox(width: double.infinity, child: action),
                      ),
                    ),
                  if (tab != null) DriverNavigation(index: tab),
                ],
              ),
            ),
    );
  }
}

const driverGap = SizedBox(height: AppSpacing.contentGap);

class DriverPair extends StatelessWidget {
  const DriverPair(this.label, this.value, {super.key});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: theme.bodySmall)),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              value,
              style: theme.titleSmall,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}

class DriverDeliveryNotFound extends StatelessWidget {
  const DriverDeliveryNotFound({super.key});

  @override
  Widget build(BuildContext context) => const DriverPage(
    title: 'Delivery not found',
    subtitle: 'Driver workspace',
    children: [
      AppCard(child: Text('Open the assigned delivery from Today or Route.')),
    ],
  );
}

Widget? driverDeliveryUnavailable(
  OrderRepository repository,
  Order order,
) => switch (order.lifecycle) {
  OrderLifecycle.dispatched => null,
  OrderLifecycle.delivered => DriverPage(
    title: 'Delivery already completed',
    subtitle: order.id,
    action: Builder(
      builder: (context) => AppButton(
        label: 'View receipt',
        onPressed: () => openRecordedReceipt(context, order.id),
      ),
    ),
    children: const [AppCard(child: Text('Proof has already been recorded.'))],
  ),
  OrderLifecycle.problemReported => DriverPage(
    title: 'Problem Reported',
    subtitle: order.id,
    children: [
      AppCard(child: Text(repository.problemReason ?? 'Delivery was stopped.')),
    ],
  ),
  _ => DriverPage(
    title: driverWaiting,
    subtitle: order.id,
    children: const [AppCard(child: Text(driverWaitingDetail))],
  ),
};

/// The Figma delivery overflow menu. Reporting is terminal in the demo.
class DriverDeliveryOptions extends StatelessWidget {
  const DriverDeliveryOptions({super.key, required this.orderId});
  final String orderId;

  Future<void> _report(BuildContext context) async {
    final repository = context.read<OrderRepository>();
    final route = ModalRoute.of(context);
    var reason = '';
    final details = await showDialog<String>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Report a problem'),
          scrollable: true,
          content: TextField(
            decoration: InputDecoration(
              labelText: 'Reason',
              errorText: reason.trim().isEmpty && reason.isNotEmpty
                  ? 'Enter a reason'
                  : null,
            ),
            onChanged: (value) => setState(() => reason = value),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialog).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: reason.trim().isEmpty
                  ? null
                  : () => Navigator.of(dialog).pop(reason),
              child: const Text('Submit report'),
            ),
          ],
        ),
      ),
    );
    if (route?.isCurrent != true || details == null) return;
    if (!repository.reportProblem(orderId, reason: details) &&
        context.mounted) {
      showAppSnackBar(
        context,
        'This delivery is no longer available to report.',
      );
    }
  }

  @override
  Widget build(BuildContext context) => PopupMenuButton<String>(
    tooltip: 'Delivery options',
    onSelected: (_) => _report(context),
    itemBuilder: (_) => const [
      PopupMenuItem(value: 'report', child: Text('Report a problem')),
    ],
  );
}

class DriverContact extends StatelessWidget {
  const DriverContact({super.key, required this.recipient});
  final String recipient;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: const Icon(Icons.phone_outlined, color: AppColors.primaryBlue),
    title: Text(recipient),
    subtitle: const Text('+20 100 000 0142 · Demo contact'),
    trailing: TextButton(
      onPressed: () =>
          showAppSnackBar(context, 'Demo only. No call was placed.'),
      child: const Text('Call'),
    ),
  );
}

/// The submitted driver's schematic, with the Figma street grid and stop labels.
class DriverMapBox extends StatelessWidget {
  const DriverMapBox({super.key, this.height = 190});

  final double height;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(AppRadius.lg),
    child: SizedBox(
      width: double.infinity,
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const CustomPaint(painter: _DriverRoutePainter()),
          Positioned(
            left: AppSpacing.sm,
            right: AppSpacing.sm,
            bottom: AppSpacing.sm,
            child: Text(
              'CAIRO · SCHEMATIC / NOT FOR NAVIGATION',
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: AppColors.ink),
            ),
          ),
        ],
      ),
    ),
  );
}

class _DriverRoutePainter extends CustomPainter {
  const _DriverRoutePainter();

  @override
  void paint(Canvas canvas, Size size) {
    Offset at(double x, double y) => Offset(size.width * x, size.height * y);
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = AppColors.surfaceMuted,
    );
    final street = Paint()
      ..color = AppColors.white
      ..strokeWidth = 4;
    for (final x in [.14, .31, .49, .68, .89]) {
      canvas.drawLine(at(x, 0), at(x, 1), street);
    }
    for (final y in [.18, .39, .61, .82]) {
      canvas.drawLine(at(0, y), at(1, y), street);
    }
    final route = Paint()
      ..color = AppColors.brightBlue
      ..strokeWidth = 4;
    final points = [
      at(.79, .19),
      at(.65, .27),
      at(.51, .27),
      at(.36, .46),
      at(.36, .60),
      at(.62, .60),
      at(.62, .69),
      at(.83, .73),
    ];
    for (var i = 1; i < points.length; i++) {
      canvas.drawLine(points[i - 1], points[i], route);
    }
    final markers = [points.first, points[3], points[6], points.last];
    for (var i = 0; i < markers.length; i++) {
      final point = markers[i];
      canvas.drawCircle(point, 12, Paint()..color = AppColors.white);
      canvas.drawCircle(point, 10, Paint()..color = AppColors.primaryBlue);
      _label(canvas, i == 0 ? 'H' : '$i', point, AppColors.white);
    }
    _label(canvas, 'El Obour hub', at(.64, .08), AppColors.ink);
    _label(canvas, 'Heliopolis', at(.15, .43), AppColors.ink);
    _label(canvas, 'Nasr City', at(.68, .53), AppColors.ink);
  }

  void _label(Canvas canvas, String text, Offset center, Color color) {
    final label = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(fontSize: 10, color: color),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    label.paint(canvas, center - Offset(label.width / 2, label.height / 2));
    label.dispose();
  }

  @override
  bool shouldRepaint(covariant _DriverRoutePainter oldDelegate) => false;
}
