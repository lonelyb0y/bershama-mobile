import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_card.dart';
import '../../models/order.dart';
import '../../models/order_status.dart';

class PharmacyOrderTimeline extends StatelessWidget {
  const PharmacyOrderTimeline({super.key, required this.order, this.window});
  final Order order;
  final String? window;

  @override
  Widget build(BuildContext context) {
    final stage = order.lifecycle;
    final prepared = stage != OrderLifecycle.submitted;
    final dispatched =
        stage == OrderLifecycle.dispatched ||
        stage == OrderLifecycle.delivered ||
        stage == OrderLifecycle.problemReported;
    final problem = stage == OrderLifecycle.problemReported;
    final delivered = stage == OrderLifecycle.delivered;
    return AppCard(
      child: Column(
        children: [
          for (final (label, info, checked) in [
            ('Order confirmed', order.createdAtLabel, true),
            (
              'Packed & checked',
              prepared
                  ? '${order.cartons} sealed cartons'
                  : 'Awaiting warehouse verification',
              prepared,
            ),
            (
              'Out for delivery',
              dispatched ? 'Courier route released' : 'Waiting for dispatch',
              dispatched,
            ),
            if (problem)
              ('Problem reported', 'See the delivery update above.', true)
            else
              (
                'Delivered',
                delivered ? 'Proof recorded' : window ?? 'Awaiting delivery',
                delivered,
              ),
          ])
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Row(
                children: [
                  Icon(
                    checked ? Icons.check_circle : Icons.radio_button_unchecked,
                    color: checked ? AppColors.primaryBlue : AppColors.slate,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        Text(
                          info,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
