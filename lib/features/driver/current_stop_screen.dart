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
import 'driver_ui.dart';

/// Screen 27 — submitted current stop, using the shared shipment.
class DriverCurrentStopScreen extends StatelessWidget {
  const DriverCurrentStopScreen({super.key, required this.orderId});
  final String? orderId;

  @override
  Widget build(BuildContext context) {
    final repository = context.watch<OrderRepository>();
    final order = driverOrder(repository, orderId);
    if (order == null) return const DriverDeliveryNotFound();
    final unavailable = driverDeliveryUnavailable(repository, order);
    if (unavailable != null) return unavailable;
    final sampleForecast = repository.hasSampleDeliveryForecast;
    final text = Theme.of(context).textTheme;

    return DriverPage(
      title: 'Next: ${order.pharmacyName}',
      subtitle: 'Stop 2 of 3 · ${AppConstants.sharedShipmentId}',
      action: AppButton(
        label: 'I’ve arrived · View delivery',
        onPressed: () =>
            openDriverOrder(context, AppRoutes.deliveryDetails, order.id),
      ),
      children: [
        if (sampleForecast) ...[
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.darkBlue,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.turn_right, color: AppColors.cyan),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        'Continue to Abbas El Akkad Street',
                        style: text.titleMedium?.copyWith(
                          color: AppColors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Sample direction · 1.2 km to next turn',
                  style: text.bodySmall?.copyWith(
                    color: AppColors.heroSubtitle,
                  ),
                ),
              ],
            ),
          ),
          driverGap,
        ],
        const DriverMapBox(height: 215),
        driverGap,
        AppCard(
          child: Column(
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.place_outlined),
                title: const Text('18 Abbas El Akkad St'),
                subtitle: const Text(
                  'Nasr City, Cairo · Ground floor pharmacy',
                ),
                trailing: DriverDeliveryOptions(orderId: order.id),
              ),
              DriverPair(
                'Estimated arrival',
                sampleForecast
                    ? '12:15 · 20 min · 6.8 km'
                    : AppConstants.etaUnavailable,
              ),
              DriverPair('Delivery window', repository.deliverySlot),
              DriverContact(recipient: order.recipientName),
            ],
          ),
        ),
        driverGap,
        const AppCard(
          child: Text(
            'Navigation preview only. This static demo does not provide live '
            'navigation. Stop safely before reviewing delivery details.',
          ),
        ),
      ],
    );
  }
}
