import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../state/cart_notifier.dart';
import 'pharmacy_ui.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartNotifier>();
    final entries = cart.entries;
    final text = Theme.of(context).textTheme;
    return PharmacyPage(
      title: 'Your cart',
      subtitle: '${cart.lineCount} medicines · ${cart.totalPacks} packs',
      action: AppButton(
        label: cart.isEmpty
            ? 'Browse medicine catalog'
            : 'Continue to checkout',
        onPressed: () => Navigator.of(context).pushNamed(
          cart.isEmpty ? AppRoutes.medicineCatalog : AppRoutes.checkout,
        ),
      ),
      body: ListView.builder(
        padding: pharmacyInset,
        itemCount: entries.length + 1,
        itemBuilder: (context, index) {
          if (cart.isEmpty) {
            return const Text(
              'Your cart is empty. Choose medicines from the catalog to start an order.',
            );
          }
          if (index == entries.length) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PriceSummary(cart: cart),
                pharmacyGap,
                Text(
                  'Stock and FEFO batches are reviewed at checkout. All prices are demo wholesale values.',
                  style: text.bodySmall,
                ),
              ],
            );
          }
          final entry = entries[index];
          final medicine = entry.medicine;
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.contentGap),
            child: AppCard(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                children: [
                  Row(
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
                              '${entry.packs} packs × ${egp(medicine.unitPriceEgp)}',
                              style: text.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Remove ${medicine.name}',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => cart.remove(medicine.id),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          egp(entry.subtotal),
                          style: text.titleSmall,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Decrease ${medicine.name} quantity',
                        icon: const Icon(Icons.remove),
                        onPressed: entry.packs > 1
                            ? () => cart.setPacks(
                                medicine.id,
                                cart.packsFor(medicine.id) - 1,
                              )
                            : null,
                      ),
                      Text('${entry.packs}'),
                      IconButton(
                        tooltip: 'Increase ${medicine.name} quantity',
                        icon: const Icon(Icons.add),
                        onPressed: entry.packs >= medicine.availablePacks
                            ? null
                            : () {
                                final packs = cart.packsFor(medicine.id);
                                if (packs < medicine.availablePacks) {
                                  cart.setPacks(medicine.id, packs + 1);
                                }
                              },
                      ),
                    ],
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
