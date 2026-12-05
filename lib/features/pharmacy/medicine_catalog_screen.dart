import 'package:flutter/material.dart';

import '../../l10n/app_strings.dart';

import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_search_bar.dart';
import '../../core/widgets/app_snack_bar.dart';
import '../../data/mock/mock_medicines.dart';
import '../../state/cart_notifier.dart';
import 'pharmacy_ui.dart';

class MedicineCatalogScreen extends StatefulWidget {
  const MedicineCatalogScreen({super.key});

  @override
  State<MedicineCatalogScreen> createState() => _MedicineCatalogScreenState();
}

class _MedicineCatalogScreenState extends State<MedicineCatalogScreen> {
  String _query = '';
  String _category = 'All';
  String _sort = 'Popular';

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartNotifier>();
    final text = Theme.of(context).textTheme;
    final medicines = mockMedicines
        .where(
          (medicine) =>
              (_category == 'All' || categoryFor(medicine) == _category) &&
              '${medicine.name} ${medicine.sku} ${medicine.dosage}'
                  .toLowerCase()
                  .contains(_query),
        )
        .toList();
    if (_sort == 'Price ↑') {
      medicines.sort((a, b) => a.unitPriceEgp.compareTo(b.unitPriceEgp));
    } else if (_sort == 'Name') {
      medicines.sort((a, b) => a.name.compareTo(b.name));
    }
    return PharmacyPage(
      title: 'Medicine catalog',
      subtitle: 'El Obour hub · Wholesale supply',
      tab: 1,
      action: AppButton(
        label:
            'View cart · ${cart.totalPacks} packs · ${egp(cart.totalEgp).split('.').first}',
        onPressed: () => Navigator.of(context).pushNamed(AppRoutes.cart),
      ),
      body: ListView.builder(
        padding: pharmacyInset,
        itemCount: medicines.length + 2,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppSearchBar(
                  onChanged: (value) =>
                      setState(() => _query = value.trim().toLowerCase()),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    for (final option in [
                      'All',
                      'Pain relief',
                      'Antibiotics',
                      'Diabetes',
                    ])
                      ChoiceChip(
                        label: LText(option),
                        selected: _category == option,
                        onSelected: (_) => setState(() => _category = option),
                      ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Available medicines',
                        style: text.titleMedium,
                      ),
                    ),
                    PopupMenuButton<String>(
                      tooltip: context.tr('Sort medicines'),
                      onSelected: (option) => setState(() => _sort = option),
                      itemBuilder: (_) => [
                        for (final option in ['Popular', 'Price ↑', 'Name'])
                          PopupMenuItem(value: option, child: LText(option)),
                      ],
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.md,
                        ),
                        child: Text(
                          'Sort: $_sort',
                          style: text.labelLarge?.copyWith(
                            color: AppColors.primaryBlue,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            );
          }
          if (index == medicines.length + 1) {
            return Text(
              medicines.isEmpty
                  ? 'No matching medicines. Try a different search or category.'
                  : 'Showing ${medicines.length} demo medicines · Wholesale prices.\nProfessional pharmacy procurement only.',
              style: text.bodySmall,
            );
          }
          final medicine = medicines[index - 1];
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.contentGap),
            child: AppCard(
              padding: const EdgeInsets.all(AppSpacing.md),
              onTap: () => Navigator.of(context).pushNamed(
                AppRoutes.medicineDetail,
                arguments: AppRoutes.medicineArgs(medicine.id),
              ),
              child: Row(
                children: [
                  PharmacyPhoto(medicine: medicine),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(medicine.name, style: text.titleSmall),
                        Text(medicine.dosage, style: text.bodySmall),
                        Text(
                          '${packCount(medicine.availablePacks)} available${categoryFor(medicine) == 'Antibiotics' ? ' · Prescription' : ''}',
                          style: text.bodySmall?.copyWith(
                            color: AppColors.primaryBlue,
                          ),
                        ),
                        Text(
                          egp(medicine.unitPriceEgp),
                          style: text.titleSmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Add ${medicine.name}',
                    icon: const Icon(
                      Icons.add_circle_outline,
                      color: AppColors.primaryBlue,
                    ),
                    onPressed:
                        cart.packsFor(medicine.id) >= medicine.availablePacks
                        ? null
                        : () {
                            if (cart.packsFor(medicine.id) >=
                                medicine.availablePacks) {
                              return;
                            }
                            cart.add(medicine);
                            showAppSnackBar(
                              context,
                              '1 pack of ${medicine.name} added',
                            );
                          },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
