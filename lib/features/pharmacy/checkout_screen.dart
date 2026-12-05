import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_snack_bar.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/repositories/order_repository.dart';
import '../../models/demo_vehicle_capacity.dart';
import '../../state/cart_notifier.dart';
import 'pharmacy_ui.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  static const _slots = [
    AppConstants.defaultDeliverySlot,
    'Today, 04 Nov · 14:00–16:00',
    'Tomorrow, 05 Nov · 09:00–11:00',
  ];
  String _slot = _slots.first;

  Future<void> _chooseSlot() async {
    final slot = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select delivery slot'),
        scrollable: true,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final slot in _slots)
              ListTile(
                title: Text(slot),
                selected: slot == _slot,
                onTap: () => Navigator.of(context).pop(slot),
              ),
          ],
        ),
      ),
    );
    if (slot != null && mounted) setState(() => _slot = slot);
  }

  void _placeOrder() {
    final cart = context.read<CartNotifier>();
    final order = context.read<OrderRepository>().placeDemoOrder({
      for (final entry in cart.entries) entry.medicine.id: entry.packs,
    }, deliverySlot: _slot);
    if (order == null) {
      showAppSnackBar(
        context,
        'Order not placed. Check stock and quantities; the demo accepts one order.',
      );
      return;
    }
    cart.clear();
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.orderConfirmation,
      (route) =>
          route.isFirst ||
          route.settings.name == AppRoutes.medicineCatalog ||
          route.settings.name == AppRoutes.pharmacyDashboard,
      arguments: AppRoutes.orderArgs(order.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartNotifier>();
    final total = egp(cart.totalEgp + (cart.isEmpty ? 0 : demoDeliveryFee));
    final cargo = estimateDemoCargo(cart.totalPacks);
    final fits = demoFleetFits(cargo);
    final text = Theme.of(context).textTheme;
    return PharmacyPage(
      title: 'Review & place order',
      subtitle: 'Secure wholesale checkout',
      action: AppButton(
        label: cart.isEmpty ? 'Place order' : 'Place order · $total',
        onPressed: cart.isEmpty || !fits ? null : _placeOrder,
      ),
      body: ListView(
        padding: pharmacyInset,
        children: [
          if (!fits) ...[
            AppCard(
              child: Text(
                'Too large for the demo fleet: ${cargo.cartons} cartons · '
                '${cargo.weightKg.toStringAsFixed(1)} kg. '
                'Return to the cart and reduce quantities.',
              ),
            ),
            pharmacyGap,
          ],
          const AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.location_on_outlined,
                    color: AppColors.primaryBlue,
                  ),
                  title: Text('Al Shifa Pharmacy'),
                  subtitle: Text('Nasr City, Cairo · Demo delivery address'),
                ),
                StatusChip(
                  label: 'Verified delivery address',
                  color: AppColors.delivered,
                ),
              ],
            ),
          ),
          pharmacyGap,
          Text('Delivery slot', style: text.labelLarge),
          const SizedBox(height: AppSpacing.xs),
          AppCard(
            padding: EdgeInsets.zero,
            onTap: _chooseSlot,
            child: ListTile(
              title: Text(_slot),
              trailing: const Icon(
                Icons.calendar_month_outlined,
                color: AppColors.primaryBlue,
              ),
            ),
          ),
          pharmacyGap,
          AppCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(
                Icons.payments_outlined,
                color: AppColors.primaryBlue,
              ),
              title: const Text('Cash on delivery'),
              subtitle: Text('Collect $total on arrival · Demo order'),
            ),
          ),
          pharmacyGap,
          PriceSummary(cart: cart),
          pharmacyGap,
          Text(
            'By placing this demo order, you acknowledge the professional procurement and delivery terms.',
            style: text.bodySmall,
          ),
        ],
      ),
    );
  }
}
