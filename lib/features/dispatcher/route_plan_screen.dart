import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_snack_bar.dart';
import '../../data/repositories/order_repository.dart';
import '../../models/demo_vehicle_capacity.dart';
import '../../models/order_status.dart';
import 'dispatcher_ui.dart';

class RoutePlanScreen extends StatelessWidget {
  const RoutePlanScreen({super.key, required this.orderId});

  final String? orderId;

  void _release(BuildContext context, String id) {
    if (ModalRoute.of(context)?.isCurrent != true) return;
    if (context.read<OrderRepository>().releaseRoute(id)) {
      openDispatcherOrder(
        context,
        AppRoutes.shipmentMonitoring,
        id,
        replace: true,
      );
    } else {
      showAppSnackBar(context, 'This route is no longer ready to release.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final repository = context.watch<OrderRepository>();
    final order = dispatcherOrder(repository, orderId);
    if (order == null) return const DispatcherNotFound();
    final assignment = repository.assignment;
    final sampleForecast = repository.hasSampleDeliveryForecast;
    final defaultCapacity = demoVehicleCapacities[AppConstants.sharedVehicle]!;
    final showDefaultLoad =
        assignment?.vehicleId == AppConstants.sharedVehicle ||
        (assignment == null &&
            sampleForecast &&
            defaultCapacity.fits((
              cartons: order.cartons,
              weightKg: order.weightKg,
            )));
    final load = showDefaultLoad
        ? 'Load ${defaultCapacity.loadedCartons + order.cartons} cartons'
        : 'Shipment: ${order.cartons} cartons';
    final text = Theme.of(context).textTheme;

    return DispatcherPage(
      title: 'Cairo East route',
      subtitle: assignment == null
          ? '${AppConstants.sharedRouteId} · El Obour hub'
          : '${assignment.routeId} · ${assignment.vehicleId} · ${assignment.driverId}',
      action: assignment == null
          ? null
          : order.lifecycle == OrderLifecycle.prepared
          ? AppButton(
              label: 'Release route to driver',
              onPressed: () => _release(context, order.id),
            )
          : AppButton(
              label: 'Monitor shipment',
              onPressed: () => openDispatcherOrder(
                context,
                AppRoutes.shipmentMonitoring,
                order.id,
              ),
            ),
      body: ListView(
        padding: dispatcherInset,
        children: [
          const _RouteSchematic(),
          DispatcherPair(
            '3 stops · 47 km',
            sampleForecast ? '11:20 → 13:05' : AppConstants.etaUnavailable,
          ),
          dispatcherGap,
          AppCard(
            child: Column(
              children: [
                DispatcherDetail(
                  icon: Icons.warehouse_outlined,
                  title: 'El Obour distribution hub',
                  description: sampleForecast ? 'Depart 11:20 · $load' : load,
                ),
                const Divider(),
                DispatcherDetail(
                  icon: Icons.place_outlined,
                  title: '1 · El Hayah Pharmacy',
                  description:
                      '18 El Hegaz St, Heliopolis'
                      '${sampleForecast ? ' · ETA 11:50 · 11:30–12:30' : ''}',
                ),
                const Divider(),
                DispatcherDetail(
                  icon: Icons.place_outlined,
                  title: '2 · ${order.pharmacyName}',
                  description:
                      '18 Abbas El Akkad St, Nasr City · '
                      '${sampleForecast ? 'ETA 12:15' : 'Delivery window'}'
                      ' · ${repository.deliverySlot}',
                ),
                const Divider(),
                DispatcherDetail(
                  icon: Icons.place_outlined,
                  title: '3 · Seif Care Pharmacy',
                  description:
                      '22 Mostafa El Nahas St, Nasr City'
                      '${sampleForecast ? ' · ETA 12:40 · 12:30–14:30' : ''}',
                ),
              ],
            ),
          ),
          dispatcherGap,
          AppCard(
            child: DispatcherDetail(
              icon: Icons.info_outline,
              title: assignment == null
                  ? 'Awaiting shipment assignment'
                  : order.lifecycle == OrderLifecycle.prepared
                  ? 'Route reviewed'
                  : 'Route released',
              description: assignment == null
                  ? 'Assign the shipment from the queue before releasing this route.'
                  : 'Ring Road → El Hegaz → Abbas El Akkad → Mostafa El Nahas.'
                        '${sampleForecast ? ' Estimated hub return 13:05.' : ''}',
            ),
          ),
          dispatcherGap,
          Text(
            sampleForecast
                ? 'Sample distances and travel times · Static route plan'
                : 'Sample distances · Static route plan',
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
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(AppRadius.lg),
    child: Stack(
      children: [
        const SizedBox(
          width: double.infinity,
          height: 156,
          child: CustomPaint(painter: _RouteSketch()),
        ),
        Positioned(
          left: 10,
          bottom: 8,
          right: 10,
          child: Text(
            'CAIRO · SCHEMATIC / NOT FOR NAVIGATION',
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: AppColors.ink),
          ),
        ),
      ],
    ),
  );
}

class _RouteSketch extends CustomPainter {
  const _RouteSketch();

  @override
  void paint(Canvas canvas, Size size) {
    Offset at(double x, double y) => Offset(x * size.width, y * size.height);
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = AppColors.surfaceMuted,
    );
    final street = Paint()
      ..color = AppColors.white
      ..strokeWidth = 4;
    for (final x in [.13, .31, .49, .68, .88]) {
      canvas.drawLine(at(x, 0), at(x, 1), street);
    }
    for (final y in [.17, .37, .58, .78]) {
      canvas.drawLine(at(0, y), at(1, y), street);
    }
    final path = Paint()
      ..color = AppColors.brightBlue
      ..strokeWidth = 4;
    final points = [
      at(.79, .18),
      at(.64, .28),
      at(.50, .28),
      at(.35, .46),
      at(.35, .62),
      at(.62, .62),
      at(.62, .71),
      at(.84, .71),
    ];
    for (var i = 1; i < points.length; i++) {
      canvas.drawLine(points[i - 1], points[i], path);
    }
    for (final point in [points.first, points[3], points[6], points.last]) {
      canvas.drawCircle(point, 9, Paint()..color = AppColors.white);
      canvas.drawCircle(point, 7, Paint()..color = AppColors.primaryBlue);
    }
  }

  @override
  bool shouldRepaint(covariant _RouteSketch oldDelegate) => false;
}
