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
import '../../models/order_status.dart';
import 'warehouse_stock.dart';
import 'warehouse_ui.dart';

class BatchFefoScreen extends StatelessWidget {
  const BatchFefoScreen({super.key, required this.medicineId});
  final String? medicineId;

  @override
  Widget build(BuildContext context) {
    final medicine = stockMedicine(medicineId);
    if (medicine == null) {
      return const WarehouseUnavailable(
        title: 'Medicine not found',
        message: 'Choose a medicine from the inventory.',
        route: AppRoutes.inventory,
      );
    }
    const id = AppConstants.sharedOrderId;
    final repository = context.watch<OrderRepository>();
    final order = repository.byId(id);
    final batches = eligibleBatches(medicine);
    final requiredPacks = repository.linePacks[medicine.id] ?? 0;
    final proposed = fefoPlan(medicine, requiredPacks);
    final allocations = {
      for (final line in proposed ?? <WarehouseAllocation>[])
        line.batch.lot: line.packs,
    };
    final isPicking = order?.lifecycle == OrderLifecycle.submitted;
    final text = Theme.of(context).textTheme;
    return WarehousePage(
      title: 'Batch & expiry',
      subtitle: '${medicine.name} · ${medicine.sku}',
      action: AppButton(
        label: isPicking ? 'Allocate FEFO batch' : 'View packed shipment',
        onPressed: requiredPacks == 0 || proposed == null
            ? null
            : () => Navigator.of(context).pushNamed(
                isPicking ? AppRoutes.pickPack : AppRoutes.dispatchReady,
                arguments: AppRoutes.orderArgs(id),
              ),
      ),
      body: ListView(
        padding: warehouseInset,
        children: [
          WarehouseNote(
            proposed == null
                ? 'Insufficient eligible stock'
                : 'FEFO allocation recommended',
            requiredPacks == 0
                ? 'This medicine is not needed for order #0842.'
                : proposed == null
                ? 'Eligible lots cannot cover $requiredPacks packs for order #0842.'
                : 'Pick the earliest eligible expiry first. ${allocations.keys.join(' and ')} ${allocations.length == 1 ? 'covers' : 'cover'} order #0842.',
          ),
          warehouseGap,
          Row(
            children: [
              Expanded(
                child: Text('Eligible batches', style: text.titleMedium),
              ),
              Text(
                '${batches.length} ${batches.length == 1 ? 'batch' : 'batches'}',
              ),
            ],
          ),
          for (final batch in batches) ...[
            warehouseGap,
            AppCard(
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(batch.lot, style: text.titleSmall)),
                      StatusChip(
                        label: batch == batches.first
                            ? 'Pick first'
                            : 'Next eligible',
                        color: batch == batches.first
                            ? AppColors.delivered
                            : AppColors.slate,
                      ),
                    ],
                  ),
                  WarehousePair(
                    'Expiry / location',
                    '${batch.expiry} · ${batch.bin}',
                  ),
                  WarehousePair(
                    'Available / reserved',
                    '${stockCount(batch.available)} / ${stockCount(batch.reserved)} packs',
                  ),
                  if (allocations[batch.lot] case final packs?)
                    WarehousePair('Order allocation', '$packs packs → #0842'),
                ],
              ),
            ),
          ],
          warehouseGap,
          if (batches.isNotEmpty)
            const AppCard(
              child: Column(
                children: [
                  WarehousePair('Quality released', 'Demo batch records'),
                  Divider(),
                  WarehousePair('Storage requirement', '15–25°C · Ambient'),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Total: ${stockCount(medicine.availablePacks)} available · ${stockCount(medicine.reservedPacks)} reserved.\nNo quarantined stock included.',
            style: text.bodySmall,
          ),
        ],
      ),
    );
  }
}
