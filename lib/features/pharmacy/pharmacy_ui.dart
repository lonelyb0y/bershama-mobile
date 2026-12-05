import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_bottom_nav.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/figma_screen_scaffold.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/mock/mock_medicines.dart';
import '../../models/medicine.dart';
import '../../models/order_status.dart';
import '../../state/cart_notifier.dart';

const pharmacyInset = EdgeInsets.all(AppSpacing.screenInset);
const pharmacyGap = SizedBox(height: AppSpacing.contentGap);
const demoDeliveryFee = 60;

String egp(num value) => AppConstants.formatEgp(value);
String packCount(int value) => egp(value).split(' ').last.split('.').first;

String categoryFor(Medicine medicine) => switch (medicine.id) {
  'PND-500-24' || 'IBP-400-10' => 'Pain relief',
  'AUG-1G-14' || 'AMX-500-21' => 'Antibiotics',
  'GLU-500-50' || 'MET-850-30' => 'Diabetes',
  _ => 'Other',
};

Medicine? medicineFor(String? id) {
  for (final medicine in mockMedicines) {
    if (medicine.id == id) return medicine;
  }
  return null;
}

class PharmacyPage extends StatelessWidget {
  const PharmacyPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.body,
    this.action,
    this.tab,
  });

  final String title;
  final String subtitle;
  final Widget body;
  final Widget? action;
  final int? tab;

  @override
  Widget build(BuildContext context) => FigmaScreenScaffold(
    eyebrow: 'PHARMACY · DEMO WORKSPACE',
    title: title,
    subtitle: subtitle,
    showBack: true,
    body: Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: body,
    ),
    bottomNavigationBar: action == null && tab == null
        ? null
        : SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (action case final action?)
                  ColoredBox(
                    color: Theme.of(context).colorScheme.surface,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.screenInset,
                        vertical: AppSpacing.sm,
                      ),
                      child: action,
                    ),
                  ),
                if (tab case final tab?) PharmacyNav(index: tab),
              ],
            ),
          ),
  );
}

class PharmacyNav extends StatelessWidget {
  const PharmacyNav({super.key, required this.index});
  final int index;

  @override
  Widget build(BuildContext context) => AppBottomNav(
    currentIndex: index,
    items: const [
      AppNavItem(icon: Icons.home_outlined, label: 'Home'),
      AppNavItem(icon: Icons.medication_outlined, label: 'Catalog'),
      AppNavItem(icon: Icons.receipt_long_outlined, label: 'Orders'),
      AppNavItem(icon: Icons.person_outline, label: 'Account'),
    ],
    onTap: (i) {
      if (i == index) return;
      Navigator.of(context).pushNamed(
        const [
          AppRoutes.pharmacyDashboard,
          AppRoutes.medicineCatalog,
          AppRoutes.orderList,
          AppRoutes.account,
        ][i],
      );
    },
  );
}

class PharmacyNotFound extends StatelessWidget {
  const PharmacyNotFound({
    super.key,
    required this.entity,
    required this.route,
  });
  final String entity;
  final String route;

  @override
  Widget build(BuildContext context) => PharmacyPage(
    title: '$entity not found',
    subtitle: 'This demo record is unavailable.',
    body: ListView(
      padding: pharmacyInset,
      children: const [Text('Open a record from the corresponding list.')],
    ),
    action: AppButton(
      label: 'Back to list',
      onPressed: () {
        if (Navigator.canPop(context)) {
          Navigator.of(context).pop();
        } else {
          Navigator.of(context).pushReplacementNamed(route);
        }
      },
    ),
  );
}

class PharmacyPhoto extends StatelessWidget {
  const PharmacyPhoto({
    super.key,
    required this.medicine,
    this.size = AppSpacing.actionHeight + AppSpacing.lg,
    this.asset,
  });
  final Medicine medicine;
  final double size;
  final String? asset;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(AppRadius.md),
    child: SizedBox.square(
      dimension: size,
      child: medicine.photoAsset.isEmpty
          ? const ColoredBox(
              color: AppColors.surfaceMuted,
              child: Icon(
                Icons.medication_outlined,
                color: AppColors.primaryBlue,
              ),
            )
          : Image.asset(asset ?? medicine.photoAsset, fit: BoxFit.cover),
    ),
  );
}

class PharmacyPair extends StatelessWidget {
  const PharmacyPair(
    this.label,
    this.value, {
    super.key,
    this.emphasis = false,
  });
  final String label;
  final String value;
  final bool emphasis;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: emphasis ? text.titleSmall : text.bodySmall,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: emphasis ? text.titleMedium : text.labelLarge,
            ),
          ),
        ],
      ),
    );
  }
}

class PriceSummary extends StatelessWidget {
  const PriceSummary({super.key, required this.cart});
  final CartNotifier cart;

  @override
  Widget build(BuildContext context) {
    final fee = cart.isEmpty ? 0 : demoDeliveryFee;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PharmacyPair(
            'Subtotal · ${cart.totalPacks} packs',
            egp(cart.totalEgp),
          ),
          PharmacyPair('Delivery fee', egp(fee)),
          const Divider(),
          PharmacyPair(
            'Total payable',
            egp(cart.totalEgp + fee),
            emphasis: true,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Demo quoted prices; no additional tax applied.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class PharmacyOrderStatus extends StatelessWidget {
  const PharmacyOrderStatus({super.key, required this.status});
  final OrderStatus status;

  @override
  Widget build(BuildContext context) => StatusChip(
    label: status.label,
    color: switch (status) {
      OrderStatus.confirmed => AppColors.confirmed,
      OrderStatus.picking => AppColors.picking,
      OrderStatus.inTransit => AppColors.inTransit,
      OrderStatus.delivered => AppColors.delivered,
      OrderStatus.exception => AppColors.exception,
      OrderStatus.pending => AppColors.slate,
    },
  );
}
