import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/mock/mock_medicines.dart';
import '../../data/repositories/order_repository.dart';
import 'driver_ui.dart';

/// Screen 28 — submitted manifest and COD card reflect the live checkout.
class DriverDeliveryDetailsScreen extends StatelessWidget {
  const DriverDeliveryDetailsScreen({super.key, required this.orderId});
  final String? orderId;

  @override
  Widget build(BuildContext context) {
    final repository = context.watch<OrderRepository>();
    final order = driverOrder(repository, orderId);
    if (order == null) return const DriverDeliveryNotFound();
    final unavailable = driverDeliveryUnavailable(repository, order);
    if (unavailable != null) return unavailable;
    final text = Theme.of(context).textTheme;

    return DriverPage(
      title: 'Delivery details',
      subtitle: '${order.id} · ${AppConstants.sharedShipmentId}',
      action: AppButton(
        label: 'Collect proof of delivery',
        onPressed: () =>
            openDriverOrder(context, AppRoutes.proofOfDelivery, order.id),
      ),
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.apartment_outlined),
                title: Text(order.pharmacyName),
                subtitle: const Text(driverAddress),
                trailing: DriverDeliveryOptions(orderId: order.id),
              ),
              DriverContact(recipient: order.recipientName),
              const StatusChip(label: 'Arrived', color: AppColors.delivered),
            ],
          ),
        ),
        driverGap,
        DriverPair(
          'Delivery manifest',
          '${order.packCount} packs · ${order.cartons} cartons',
        ),
        driverGap,
        AppCard(
          child: Column(
            children: [
              for (final medicine in mockMedicines)
                if (repository.linePacks[medicine.id] case final int count)
                  DriverPair(
                    '${medicine.name} · ${medicine.dosage.split(' · ').first}',
                    '$count × ${medicine.packLabel}',
                  ),
              const Divider(),
              DriverPair('Carton seals', driverSeals(order)),
            ],
          ),
        ),
        driverGap,
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DriverPair(
                'Cash to collect',
                AppConstants.formatEgp(order.cod ? order.totalEgp : 0),
              ),
              driverGap,
              Text(
                'Count with the recipient before confirming payment.',
                style: text.bodySmall,
              ),
            ],
          ),
        ),
        driverGap,
        const AppCard(
          child: Text(
            'Recipient verification required · Confirm cartons, intact seals '
            'and recipient signature before completing the stop.',
          ),
        ),
      ],
    );
  }
}
