import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/repositories/order_repository.dart';
import 'pharmacy_order_timeline.dart';
import 'pharmacy_ui.dart';

class OrderConfirmationScreen extends StatelessWidget {
  const OrderConfirmationScreen({super.key, required this.orderId});
  final String? orderId;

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
    final slot = order.id == AppConstants.sharedOrderId
        ? repository.deliverySlot
        : 'Not recorded';
    final text = Theme.of(context).textTheme;
    return PharmacyPage(
      title: 'Order confirmed',
      subtitle: 'Placed ${order.createdAtLabel}',
      action: AppButton(
        label: 'View order details',
        onPressed: () => Navigator.of(context).pushNamed(
          AppRoutes.orderTracking,
          arguments: AppRoutes.orderArgs(order.id),
        ),
      ),
      body: ListView(
        padding: pharmacyInset,
        children: [
          const Center(
            child: CircleAvatar(
              radius: AppSpacing.xxxl,
              backgroundColor: AppColors.successTint,
              child: Icon(Icons.check, color: AppColors.delivered),
            ),
          ),
          pharmacyGap,
          Text(
            'Your supply is in motion.',
            textAlign: TextAlign.center,
            style: text.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Order ${order.id} is shared with the demo El Obour warehouse.',
            textAlign: TextAlign.center,
            style: text.bodySmall,
          ),
          pharmacyGap,
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PharmacyPair('Delivery window', slot),
                PharmacyPair('Deliver to', order.pharmacyName),
                PharmacyPair(
                  '${order.packCount} packs · ${order.itemCount} medicines',
                  egp(order.totalEgp),
                ),
                if (order.cod)
                  const StatusChip(
                    label: 'Cash on delivery',
                    color: AppColors.primaryBlue,
                  ),
              ],
            ),
          ),
          pharmacyGap,
          if (order.id == AppConstants.sharedOrderId)
            PharmacyOrderTimeline(order: order, window: slot),
          pharmacyGap,
          Text(
            'Demo order · No purchase has been made.',
            textAlign: TextAlign.center,
            style: text.bodySmall,
          ),
        ],
      ),
    );
  }
}
