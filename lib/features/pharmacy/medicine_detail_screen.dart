import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/status_chip.dart';
import '../../state/cart_notifier.dart';
import 'pharmacy_ui.dart';

class MedicineDetailScreen extends StatefulWidget {
  const MedicineDetailScreen({super.key, required this.medicineId});
  final String? medicineId;

  @override
  State<MedicineDetailScreen> createState() => _MedicineDetailScreenState();
}

class _MedicineDetailScreenState extends State<MedicineDetailScreen> {
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final medicine = medicineFor(widget.medicineId);
    if (medicine == null) {
      return const PharmacyNotFound(
        entity: 'Medicine',
        route: AppRoutes.medicineCatalog,
      );
    }
    final cart = context.watch<CartNotifier>();
    final text = Theme.of(context).textTheme;
    final available = medicine.availablePacks;
    final current = cart.packsFor(medicine.id);
    final quantity = available == 0
        ? 0
        : (_selected ?? current).clamp(1, available);
    return PharmacyPage(
      title: 'Medicine details',
      subtitle: 'SKU ${medicine.sku}',
      action: AppButton(
        label: available == 0
            ? 'Out of stock'
            : 'Add $quantity packs · ${egp(quantity * medicine.unitPriceEgp)}',
        onPressed: available == 0
            ? null
            : () {
                if (cart.packsFor(medicine.id) == 0) {
                  cart.add(medicine, packs: quantity);
                } else {
                  cart.setPacks(medicine.id, quantity);
                }
                Navigator.of(context).pushNamed(AppRoutes.cart);
              },
      ),
      body: ListView(
        padding: pharmacyInset,
        children: [
          AppCard(
            padding: EdgeInsets.zero,
            child: Center(
              child: PharmacyPhoto(
                medicine: medicine,
                size: AppSpacing.searchHeight * 3 + AppSpacing.lg,
                asset: medicine.id == 'PND-500-24'
                    ? 'assets/images/figma-export/medicine-detail.jpg'
                    : null,
              ),
            ),
          ),
          pharmacyGap,
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              StatusChip(
                label: available > 0 ? 'In stock' : 'Out of stock',
                color: available > 0
                    ? AppColors.delivered
                    : AppColors.exception,
              ),
              StatusChip(
                label: categoryFor(medicine),
                color: AppColors.primaryBlue,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(medicine.name, style: text.headlineSmall),
          Text('${medicine.dosage} / pack', style: text.bodySmall),
          Text(
            egp(medicine.unitPriceEgp),
            style: text.titleLarge?.copyWith(color: AppColors.primaryBlue),
          ),
          pharmacyGap,
          AppCard(
            child: Column(
              children: [
                PharmacyPair(
                  'Available / reserved',
                  '${packCount(available)} / ${packCount(medicine.reservedPacks)} packs',
                ),
                PharmacyPair(
                  'FEFO batch',
                  medicine.fefoEligible ? medicine.lot : 'Not eligible',
                ),
                PharmacyPair('Expiry', medicine.earliestExpiry),
                const PharmacyPair('Storage', '15–25°C · Dry place'),
              ],
            ),
          ),
          pharmacyGap,
          Row(
            children: [
              Expanded(
                child: Text(
                  'Quantity in packs\nMinimum 1 · Available ${packCount(available)}',
                ),
              ),
              IconButton(
                tooltip: 'Decrease quantity',
                icon: const Icon(Icons.remove),
                onPressed: quantity > 1
                    ? () => setState(() => _selected = quantity - 1)
                    : null,
              ),
              Text('$quantity', style: text.titleMedium),
              IconButton(
                tooltip: 'Increase quantity',
                icon: const Icon(Icons.add),
                onPressed: quantity < available
                    ? () => setState(() => _selected = quantity + 1)
                    : null,
              ),
            ],
          ),
          pharmacyGap,
          Text(
            'Procurement information only. Follow approved product labeling; not clinical advice.',
            style: text.bodySmall,
          ),
        ],
      ),
    );
  }
}
