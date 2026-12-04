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
import '../../models/order_status.dart';
import 'warehouse_ui.dart';

class DispatchReadyScreen extends StatelessWidget {
  const DispatchReadyScreen({super.key, required this.orderId});
  final String? orderId;

  Future<void> _handoff(BuildContext context, String id) async {
    final confirmed = await confirmWarehouseAction(
      context,
      title: 'Send shipment to dispatch?',
      message:
          'Hand off ${AppConstants.sharedShipmentId} from dispatch lane ${AppConstants.sharedStaging} for logistics assignment.',
      action: 'Confirm handoff',
    );
    if (!confirmed || !context.mounted) return;
    final repository = context.read<OrderRepository>();
    if (repository.enqueue(id)) {
      _openQueue(context);
    } else {
      showAppSnackBar(context, 'Shipment is not ready for the dispatch queue.');
    }
  }

  void _openQueue(BuildContext context) {
    if (ModalRoute.of(context)?.isCurrent != true) return;
    Navigator.of(context).pushNamed(AppRoutes.assignmentQueue);
  }

  @override
  Widget build(BuildContext context) {
    final repository = context.watch<OrderRepository>();
    final id = orderId;
    final order = id == null ? null : repository.byId(id);
    if (order == null) {
      return const WarehouseUnavailable(
        title: 'Order not found',
        message: 'Open an order from the warehouse overview.',
        route: AppRoutes.warehouseDashboard,
      );
    }
    if (order.id != AppConstants.sharedOrderId) {
      return const WarehouseUnavailable(
        title: 'Dispatch unavailable',
        message: 'Only the shared demo order can be handed off.',
        route: AppRoutes.warehouseDashboard,
      );
    }
    final stage = order.lifecycle;
    if (stage == OrderLifecycle.submitted) {
      return WarehousePage(
        title: 'Packing not complete',
        subtitle: order.id,
        body: ListView(
          padding: warehouseInset,
          children: const [
            WarehouseNote(
              'Not ready for dispatch',
              'Verify the FEFO pick quantities and carton seals before sending the shipment.',
            ),
          ],
        ),
        action: AppButton(
          label: 'Open pick & pack',
          onPressed: () => Navigator.of(context).pushNamed(
            AppRoutes.pickPack,
            arguments: AppRoutes.orderArgs(order.id),
          ),
        ),
      );
    }
    final queued = repository.queued;
    final text = Theme.of(context).textTheme;
    return WarehousePage(
      title: switch (stage) {
        OrderLifecycle.prepared => 'Ready for dispatch',
        OrderLifecycle.dispatched => 'Shipment dispatched',
        OrderLifecycle.delivered => 'Shipment delivered',
        OrderLifecycle.problemReported => 'Shipment exception',
        OrderLifecycle.submitted => 'Packing not complete',
      },
      subtitle: '${order.id} · ${stage.label}',
      tab: 2,
      action: AppButton(
        label: queued ? 'Open dispatch queue' : 'Send to dispatch queue',
        onPressed: queued
            ? () => _openQueue(context)
            : stage == OrderLifecycle.prepared
            ? () => _handoff(context, order.id)
            : null,
      ),
      body: ListView(
        padding: warehouseInset,
        children: [
          const Center(
            child: CircleAvatar(
              radius: AppSpacing.xxxl,
              backgroundColor: AppColors.infoTint,
              child: Icon(
                Icons.inventory_2_outlined,
                color: AppColors.primaryBlue,
              ),
            ),
          ),
          warehouseGap,
          Text(
            'Checked. Sealed. Ready.',
            textAlign: TextAlign.center,
            style: text.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '${order.packCount} packs verified for ${order.pharmacyName}.',
            textAlign: TextAlign.center,
            style: text.bodySmall,
          ),
          warehouseGap,
          AppCard(
            child: Column(
              children: [
                const WarehousePair(
                  'Shipment reference',
                  AppConstants.sharedShipmentId,
                ),
                if (stage == OrderLifecycle.prepared)
                  const WarehousePair(
                    'Staging location',
                    'Dispatch lane ${AppConstants.sharedStaging}',
                  ),
                WarehousePair(
                  'Cartons / gross weight',
                  '${order.cartons} cartons / ${order.weightKg.toStringAsFixed(2)} kg',
                ),
                WarehousePair(
                  'Seal numbers',
                  List.generate(
                    order.cartons,
                    (index) => 'B${2701 + index}',
                  ).join(' · '),
                ),
              ],
            ),
          ),
          warehouseGap,
          AppCard(
            child: Column(
              children: [
                WarehouseCheck(
                  title: 'FEFO & quantities verified',
                  description:
                      '${order.itemCount} medicine lines · ${order.packCount} packs',
                  badge: const StatusChip(
                    label: 'Verified',
                    color: AppColors.delivered,
                  ),
                ),
                const Divider(),
                const WarehouseCheck(
                  title: 'Packing quality approved',
                  description: 'Carton seals verified · Demo record',
                  badge: StatusChip(
                    label: 'Verified',
                    color: AppColors.delivered,
                  ),
                ),
              ],
            ),
          ),
          warehouseGap,
          WarehouseNote(
            queued ? 'Handoff confirmed' : 'Next: logistics assignment',
            'The dispatcher assigns a vehicle, driver and route before the shipment leaves El Obour hub.',
          ),
          warehouseGap,
          Text(
            'Ambient handling 15–25°C · Demo dispatch record.',
            style: text.bodySmall,
          ),
        ],
      ),
    );
  }
}
