import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/figma_screen_scaffold.dart';
import '../../data/repositories/order_repository.dart';
import '../../models/order_status.dart';
import 'driver_ui.dart';

/// Screen 25 — Today dashboard. Copy/values from Figma `11:13337`.
class DriverShell extends StatelessWidget {
  const DriverShell({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final repository = context.watch<OrderRepository>();
    final order = driverOrder(repository, AppConstants.sharedOrderId);
    final lifecycle = order?.lifecycle;
    final released = lifecycle == OrderLifecycle.dispatched;
    final sampleForecast = repository.hasSampleDeliveryForecast;
    final delivered = lifecycle == OrderLifecycle.delivered;
    final reported = lifecycle == OrderLifecycle.problemReported;
    final waiting = !released && !delivered && !reported;
    final assignment = repository.assignment;
    final vehicle = assignment?.vehicleId ?? AppConstants.sharedVehicle;
    final routeId = assignment?.routeId ?? AppConstants.sharedRouteId;
    final shiftCash = AppConstants.formatEgp(
      driverPreviousCash + (repository.proof?.cashCollectedEgp ?? 0),
    ).replaceFirst(RegExp(r'\.00$'), '');
    return FigmaScreenScaffold(
      eyebrow: driverEyebrow,
      title: 'Let’s deliver, Ahmed',
      subtitle: waiting
          ? 'Cairo East · Shift ends 17:00'
          : 'Cairo East · $vehicle · Shift ends 17:00',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenInset,
          AppSpacing.lg,
          AppSpacing.screenInset,
          AppSpacing.xl,
        ),
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.darkBlue,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'YOUR ROUTE TODAY · $routeId',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.heroSubtitle,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  waiting
                      ? driverWaiting
                      : released
                      ? 'Next stop: Al Shifa'
                      : 'Next stop: $driverNextStop',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: AppColors.white,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  waiting
                      ? driverWaitingDetail
                      : released
                      ? sampleForecast
                            ? 'Nasr City · ETA 12:15 · 6.8 km away'
                            : 'Delivery window · ${repository.deliverySlot}\n'
                                  '${AppConstants.etaUnavailable}'
                      : driverNextAddressLabel(sampleForecast),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.cyan,
                  ),
                ),
              ],
            ),
          ),
          if (!waiting) ...[
            driverGap,
            Row(
              children: <Widget>[
                FigmaKpi(
                  label: 'Stops completed',
                  value: delivered ? '2 / 3' : '1 / 3',
                  caption: released ? '2 remaining today' : '1 remaining today',
                ),
                const SizedBox(width: AppSpacing.md),
                FigmaKpi(
                  label: 'Cash collected',
                  value: shiftCash,
                  caption: delivered ? '2 signed receipts' : '1 signed receipt',
                ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Expanded(
                child: Text(
                  'Current delivery',
                  style: theme.textTheme.titleMedium,
                ),
              ),
              TextButton(
                style: theme.brightness == Brightness.dark
                    ? TextButton.styleFrom(
                        foregroundColor: theme.colorScheme.tertiary,
                      )
                    : null,
                onPressed: () => openDriverRoute(context),
                child: const Text('View route'),
              ),
            ],
          ),
          if (order != null && !waiting) ...[
            driverGap,
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(order.pharmacyName, style: theme.textTheme.titleMedium),
                  Text(driverAddress, style: theme.textTheme.bodySmall),
                  const SizedBox(height: AppSpacing.sm),
                  const DriverPair(
                    'Order / shipment',
                    '#0842 / ${AppConstants.sharedShipmentId}',
                  ),
                  DriverPair(
                    'Packages',
                    '${order.cartons} cartons · ${order.weightKg} kg',
                  ),
                  if (reported) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text('Problem Reported · ${repository.problemReason}'),
                  ],
                  if (released || delivered) ...[
                    const SizedBox(height: AppSpacing.sm),
                    SizedBox(
                      width: double.infinity,
                      child: AppButton(
                        label: released ? 'Open current stop' : 'View receipt',
                        icon: released
                            ? Icons.near_me_outlined
                            : Icons.receipt_long_outlined,
                        onPressed: () => openDriverOrder(
                          context,
                          released
                              ? AppRoutes.currentStop
                              : AppRoutes.completedReceipt,
                          order.id,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            driverGap,
            const AppCard(
              child: Text(
                'Vehicle check complete · Cargo 21.4°C · Ambient range 15–25°C',
              ),
            ),
          ],
          driverGap,
          Text('Demo driver workspace', style: theme.textTheme.bodySmall),
        ],
      ),
      bottomNavigationBar: const DriverNavigation(index: 0),
    );
  }
}
