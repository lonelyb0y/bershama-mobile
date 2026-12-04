import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/repositories/order_repository.dart';
import '../../models/order_status.dart';
import 'driver_ui.dart';

/// Screen 26 — submitted route list and schematic, backed by the shared order.
class DriverRouteStopsScreen extends StatelessWidget {
  const DriverRouteStopsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = context.watch<OrderRepository>();
    final order = driverOrder(repository, AppConstants.sharedOrderId);
    if (order == null) return const DriverDeliveryNotFound();
    final active = order.lifecycle == OrderLifecycle.dispatched;
    final sampleForecast = repository.hasSampleDeliveryForecast;
    final delivered = order.lifecycle == OrderLifecycle.delivered;
    final problem = order.lifecycle == OrderLifecycle.problemReported;
    final visibleRoute = active || delivered || problem;
    final completed = delivered ? 2 : 1;
    final remaining = 3 - completed - (problem ? 1 : 0);
    final assignment = repository.assignment;

    return DriverPage(
      title: 'Your route & stops',
      subtitle: visibleRoute
          ? '${assignment?.routeId ?? AppConstants.sharedRouteId} · Cairo East · 47 km planned'
          : 'Cairo East · Dispatch review',
      tab: 1,
      notifications: true,
      children: [
        if (!visibleRoute)
          const AppCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.hourglass_empty),
              title: Text(driverWaiting),
              subtitle: Text(driverWaitingDetail),
            ),
          )
        else ...[
          const DriverMapBox(),
          driverGap,
          DriverPair('$completed of 3 delivered', '$remaining stops remaining'),
          driverGap,
          AppCard(
            child: Column(
              children: [
                _RouteStop(
                  icon: Icons.check_circle_outline,
                  title: 'El Hayah Pharmacy',
                  subtitle: sampleForecast
                      ? 'Heliopolis · Delivered 11:48'
                      : 'Heliopolis · Delivered',
                  status: 'Done',
                  color: AppColors.delivered,
                ),
                const Divider(),
                _RouteStop(
                  icon: active ? Icons.near_me_outlined : Icons.place_outlined,
                  title: order.pharmacyName,
                  subtitle: active
                      ? sampleForecast
                            ? 'Nasr City · ETA 12:15 · ${AppConstants.sharedShipmentId}'
                            : 'Delivery window · ${repository.deliverySlot}\n'
                                  '${AppConstants.etaUnavailable}'
                      : AppConstants.sharedShipmentId,
                  status: delivered ? 'Done' : (problem ? 'Exception' : 'Next'),
                  color: delivered
                      ? AppColors.delivered
                      : (problem ? AppColors.exception : AppColors.primaryBlue),
                  onTap: active
                      ? () => openDriverOrder(
                          context,
                          AppRoutes.currentStop,
                          order.id,
                        )
                      : null,
                ),
                if (active) ...[
                  Text(
                    '$driverAddress · ${order.cartons} cartons · '
                    '${AppConstants.formatEgp(order.totalEgp)} COD',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  driverGap,
                  SizedBox(
                    width: double.infinity,
                    child: AppButton(
                      label: 'Open current stop',
                      onPressed: () => openDriverOrder(
                        context,
                        AppRoutes.currentStop,
                        order.id,
                      ),
                    ),
                  ),
                ],
                const Divider(),
                _RouteStop(
                  icon: Icons.place_outlined,
                  title: driverNextStop,
                  subtitle: driverNextAddressLabel(sampleForecast),
                  status: active ? 'Pending' : 'Next',
                  color: active ? AppColors.slate : AppColors.primaryBlue,
                ),
              ],
            ),
          ),
          driverGap,
          AppCard(
            child: Column(
              children: [
                DriverPair(
                  'Remaining cargo',
                  '${8 + (delivered ? 0 : order.cartons)} cartons',
                ),
                DriverPair(
                  'Return to El Obour hub',
                  sampleForecast
                      ? 'Estimated 13:05'
                      : AppConstants.etaUnavailable,
                ),
              ],
            ),
          ),
          driverGap,
          Text(
            'Sample route · Safe driving first. Review directions only when parked.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ],
    );
  }
}

class _RouteStop extends StatelessWidget {
  const _RouteStop({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.color,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String status;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: color),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: StatusChip(label: status, color: color),
      onTap: onTap,
    ),
  );
}
