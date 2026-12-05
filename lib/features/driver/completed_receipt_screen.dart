import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/repositories/order_repository.dart';
import '../../models/order_status.dart';
import 'driver_ui.dart';

/// Screen 30 — submitted receipt layout, populated only by recorded proof.
class DriverCompletedReceiptScreen extends StatelessWidget {
  const DriverCompletedReceiptScreen({super.key, required this.orderId});
  final String? orderId;

  @override
  Widget build(BuildContext context) {
    final repository = context.watch<OrderRepository>();
    final order = driverOrder(repository, orderId);
    if (order == null) return const DriverDeliveryNotFound();
    final proof = repository.proof;
    if (order.lifecycle != OrderLifecycle.delivered || proof == null) {
      return DriverPage(
        title: 'No delivery receipt yet',
        subtitle: order.id,
        tab: 2,
        notifications: true,
        children: [
          AppCard(
            child: Text(
              order.lifecycle == OrderLifecycle.problemReported
                  ? 'A delivery problem was reported. No receipt was created.'
                  : 'Confirm proof of delivery to create a receipt.',
            ),
          ),
        ],
      );
    }
    final text = Theme.of(context).textTheme;

    return DriverPage(
      title: 'Delivery completed',
      subtitle: 'Receipt $driverReceiptId',
      tab: 2,
      notifications: true,
      action: AppButton(
        label: 'Continue to next stop',
        onPressed: () => openDriverRoute(context),
      ),
      children: [
        Column(
          children: [
            const CircleAvatar(
              radius: AppSpacing.xxxl,
              backgroundColor: AppColors.successTint,
              foregroundColor: AppColors.delivered,
              child: Icon(Icons.check_circle_outline),
            ),
            driverGap,
            Text(
              'Delivered with confidence.',
              textAlign: TextAlign.center,
              style: text.titleLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              '${order.pharmacyName} · ${AppConstants.sharedOrderDate}',
              textAlign: TextAlign.center,
              style: text.bodySmall,
            ),
          ],
        ),
        driverGap,
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(order.id, style: text.titleSmall),
                  const StatusChip(
                    label: 'Delivered',
                    color: AppColors.delivered,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              DriverPair('Received by', proof.recipient),
              DriverPair(
                'Packages delivered',
                '${order.cartons} cartons · ${order.packCount} packs',
              ),
              DriverPair(
                'Cash received',
                AppConstants.formatEgp(proof.cashCollectedEgp),
              ),
              const Divider(),
              const DriverPair(
                'Proof of delivery',
                'Signature & seals verified',
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Receipt shared with pharmacy and dispatch in this demo.',
                style: text.bodySmall,
              ),
            ],
          ),
        ),
        driverGap,
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Next: $driverNextStop', style: text.titleSmall),
              Text(driverNextAddress, style: text.bodySmall),
              const SizedBox(height: AppSpacing.sm),
              const DriverPair('Route progress', '2 of 3 stops delivered'),
              DriverPair(
                'Cash held this shift',
                AppConstants.formatEgp(
                  driverPreviousCash + proof.cashCollectedEgp,
                ),
              ),
            ],
          ),
        ),
        driverGap,
        Text(
          'Sample receipt · No payment transaction processed',
          style: text.bodySmall,
        ),
      ],
    );
  }
}
