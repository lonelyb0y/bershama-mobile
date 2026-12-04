import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../data/repositories/order_repository.dart';
import '../../models/order_status.dart';
import 'pharmacy_order_timeline.dart';
import 'pharmacy_ui.dart';

class OrderTrackingScreen extends StatelessWidget {
  const OrderTrackingScreen({
    super.key,
    required this.orderId,
    this.fromOrderList = false,
  });
  final String? orderId;
  final bool fromOrderList;

  void _backToOrders(BuildContext context) {
    if (ModalRoute.of(context)?.isCurrent != true) return;
    final navigator = Navigator.of(context);
    if (fromOrderList && navigator.canPop()) {
      navigator.pop();
    } else {
      navigator.pushReplacementNamed(AppRoutes.orderList);
    }
  }

  @override
  Widget build(BuildContext context) {
    final repository = context.watch<OrderRepository>();
    final id = orderId;
    final order = id == null ? null : repository.byId(id);
    if (order == null) {
      return const PharmacyNotFound(
        entity: 'Order',
        route: AppRoutes.orderList,
      );
    }
    final shared = order.id == AppConstants.sharedOrderId;
    final slot = shared ? repository.deliverySlot : null;
    final assignment = shared ? repository.assignment : null;
    final proof = shared ? repository.proof : null;
    final problem = shared ? repository.problemReason : null;
    final title = switch (order.status) {
      OrderStatus.inTransit => 'Your delivery is close',
      OrderStatus.delivered => 'Delivery completed',
      OrderStatus.exception => 'Delivery problem',
      _ => 'Order tracking',
    };
    final text = Theme.of(context).textTheme;
    return PharmacyPage(
      title: title,
      subtitle:
          order.id + (shared ? ' · ${AppConstants.sharedShipmentId}' : ''),
      action: AppButton(
        label: 'Back to orders',
        variant: AppButtonVariant.secondary,
        onPressed: () => _backToOrders(context),
      ),
      body: ListView(
        padding: pharmacyInset,
        children: [
          Row(
            children: [
              PharmacyOrderStatus(status: order.status),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  order.status == OrderStatus.exception
                      ? 'Delivery update'
                      : order.lifecycle.label,
                  style: text.titleSmall,
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
          pharmacyGap,
          if (shared && order.status == OrderStatus.inTransit) ...[
            const _RouteSchematic(),
            pharmacyGap,
          ],
          AppCard(
            child: Column(
              children: [
                if (assignment != null)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.person_outline,
                      color: AppColors.primaryBlue,
                    ),
                    title: Text(assignment.driverId),
                    subtitle: Text(
                      '${assignment.vehicleId} · ${AppConstants.sharedRouteName} route',
                    ),
                  ),
                PharmacyPair('Deliver to', order.pharmacyName),
                if (slot != null) PharmacyPair('Delivery window', slot),
                PharmacyPair(
                  'Shipment',
                  '${order.cartons} cartons · ${order.packCount} packs',
                ),
                if (problem != null) PharmacyPair('Problem reported', problem),
                if (proof != null)
                  PharmacyPair('Cash collected', egp(proof.cashCollectedEgp)),
              ],
            ),
          ),
          pharmacyGap,
          if (shared) ...[
            PharmacyOrderTimeline(order: order, window: slot),
            pharmacyGap,
          ],
          PharmacyPair(
            order.cod ? 'Cash on delivery' : 'Order total',
            egp(order.totalEgp),
            emphasis: true,
          ),
          pharmacyGap,
          Text(
            'Sample tracking snapshot · Not live courier location',
            style: text.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _RouteSchematic extends StatelessWidget {
  const _RouteSchematic();

  @override
  Widget build(BuildContext context) => AppCard(
    radius: AppRadius.lg,
    padding: EdgeInsets.zero,
    child: Column(
      children: [
        const SizedBox(
          height: AppSpacing.actionHeight * 3,
          width: double.infinity,
          child: CustomPaint(painter: _RoutePainter()),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Text(
            'El Obour → Nasr City · Schematic, not for navigation',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    ),
  );
}

class _RoutePainter extends CustomPainter {
  const _RoutePainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = AppColors.surfaceMuted,
    );
    final street = Paint()
      ..color = AppColors.white
      ..strokeWidth = 4;
    Offset at(double x, double y) => Offset(x * size.width, y * size.height);
    for (final x in [0.14, 0.31, 0.5, 0.68, 0.88]) {
      canvas.drawLine(at(x, 0), at(x, 1), street);
    }
    for (final y in [0.18, 0.39, 0.6, 0.82]) {
      canvas.drawLine(at(0, y), at(1, y), street);
    }
    final route = Paint()
      ..color = AppColors.brightBlue
      ..strokeWidth = 4;
    final points = [
      at(.78, .18),
      at(.51, .29),
      at(.35, .49),
      at(.35, .6),
      at(.62, .6),
      at(.62, .71),
      at(.84, .71),
    ];
    for (var i = 1; i < points.length; i++) {
      canvas.drawLine(points[i - 1], points[i], route);
    }
    for (final point in [points.first, points[2], points[5], points.last]) {
      canvas.drawCircle(point, 9, Paint()..color = AppColors.white);
      canvas.drawCircle(point, 7, Paint()..color = AppColors.primaryBlue);
    }
  }

  @override
  bool shouldRepaint(covariant _RoutePainter oldDelegate) => false;
}
