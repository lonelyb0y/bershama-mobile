import 'package:flutter/material.dart';

import '../../l10n/app_strings.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_search_bar.dart';
import '../../data/mock/mock_medicines.dart';
import 'inventory_item_preview.dart';
import 'warehouse_stock.dart';
import 'warehouse_ui.dart';

enum _StockFilter {
  all('All stock'),
  low('Low stock'),
  expiry('Expiry alerts');

  const _StockFilter(this.label);
  final String label;
}

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  var _filter = _StockFilter.all;
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final products = mockMedicines.where((medicine) {
      final matchesFilter = switch (_filter) {
        _StockFilter.all => true,
        _StockFilter.low => medicine.availablePacks <= 500,
        _StockFilter.expiry => hasExpiryAlert(medicine),
      };
      return matchesFilter &&
          [
            medicine.name,
            medicine.sku,
            medicine.dosage,
            medicine.lot,
            for (final batch in eligibleBatches(medicine)) batch.lot,
          ].join(' ').toLowerCase().contains(_query);
    }).toList();
    final text = Theme.of(context).textTheme;
    return WarehousePage(
      title: 'Inventory',
      subtitle: '${mockMedicines.length} demo SKUs · El Obour warehouse',
      tab: 1,
      body: ListView.builder(
        padding: warehouseInset,
        itemCount: products.length + 2,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppSearchBar(
                  hint: 'Search medicine, SKU or batch',
                  onChanged: (value) =>
                      setState(() => _query = value.trim().toLowerCase()),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    for (final option in _StockFilter.values)
                      ChoiceChip(
                        label: LText(option.label),
                        selected: _filter == option,
                        onSelected: (_) => setState(() => _filter = option),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                const Row(
                  children: [
                    Expanded(child: LText('MEDICINE / SKU')),
                    LText('PACK QUANTITIES'),
                  ],
                ),
                warehouseGap,
              ],
            );
          }
          if (index == products.length + 1) {
            if (products.isEmpty) return const LText('No matching stock');
            return Text(
              'Available excludes reserved stock · ${products.length} sample SKUs shown.\n'
              '${switch (_filter) {
                _StockFilter.expiry => 'Expiry alerts use a 120-day window from the demo date.',
                _StockFilter.low => 'Low stock: 500 available packs or fewer.',
                _StockFilter.all => 'Demo stock snapshot.',
              }}',
              style: text.bodySmall,
            );
          }
          final medicine = products[index - 1];
          final name = stockName(medicine);
          final isArabic = Localizations.localeOf(context).languageCode == 'ar';
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.contentGap),
            child: AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => Navigator.of(context).pushNamed(
                        AppRoutes.batchFefo,
                        arguments: AppRoutes.medicineArgs(medicine.id),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          AppSpacing.lg,
                          AppSpacing.lg,
                          AppSpacing.xs,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(name, style: text.titleSmall),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              '${medicine.sku} · Bin ${medicine.bin}',
                              style: text.bodySmall,
                            ),
                            const Divider(),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (final (label, value) in [
                                  (
                                    'Available',
                                    stockCount(medicine.availablePacks),
                                  ),
                                  (
                                    'Reserved',
                                    stockCount(medicine.reservedPacks),
                                  ),
                                  ('Earliest expiry', medicine.earliestExpiry),
                                ])
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        LText(label, style: text.bodySmall),
                                        Text(
                                          value,
                                          style: label == 'Available'
                                              ? text.titleLarge?.copyWith(
                                                  color: AppColors.primaryBlue,
                                                )
                                              : text.titleSmall,
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                    ),
                    child: TextButton.icon(
                      onPressed: () =>
                          showInventoryItemPreview(context, medicine),
                      icon: const Icon(Icons.view_in_ar_outlined),
                      label: Text(
                        isArabic ? 'عرض ثلاثي الأبعاد' : 'View in 3D',
                        semanticsLabel: isArabic
                            ? 'عرض $name ثلاثي الأبعاد'
                            : 'View $name in 3D',
                      ),
                    ),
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
