import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_snack_bar.dart';
import '../../data/repositories/order_repository.dart';
import '../../models/demo_vehicle_capacity.dart';
import 'dispatcher_ui.dart';

class ShipmentAssignmentScreen extends StatefulWidget {
  const ShipmentAssignmentScreen({super.key, required this.orderId});

  final String? orderId;

  @override
  State<ShipmentAssignmentScreen> createState() =>
      _ShipmentAssignmentScreenState();
}

class _ShipmentAssignmentScreenState extends State<ShipmentAssignmentScreen> {
  String _vehicle = AppConstants.sharedVehicle;

  void _confirm(String id) {
    if (ModalRoute.of(context)?.isCurrent != true) return;
    if (context.read<OrderRepository>().assign(
      id,
      driverId: dispatcherDriver,
      vehicleId: _vehicle,
      routeId: AppConstants.sharedRouteId,
    )) {
      openDispatcherOrder(context, AppRoutes.routePlan, id, replace: true);
    } else {
      showAppSnackBar(context, 'This shipment is no longer ready to assign.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final repository = context.watch<OrderRepository>();
    final order = dispatcherOrder(repository, widget.orderId);
    if (order == null) return const DispatcherNotFound();
    final ready = canAssignShipment(repository, order);
    final text = Theme.of(context).textTheme;
    final capacity = demoVehicleCapacities[_vehicle]!;
    final fits = capacity.fits((
      cartons: order.cartons,
      weightKg: order.weightKg,
    ));
    final defaultVehicle = _vehicle == AppConstants.sharedVehicle;
    return DispatcherPage(
      title: 'Assign shipment',
      subtitle:
          '${AppConstants.sharedShipmentId} · Order ${dispatcherOrderRef(order)}',
      action: ready
          ? AppButton(
              label: 'Confirm assignment to CE-04',
              onPressed: fits ? () => _confirm(order.id) : null,
            )
          : null,
      body: ListView(
        padding: dispatcherInset,
        children: [
          AppCard(
            child: Column(
              children: [
                DispatcherDetail(
                  icon: Icons.inventory_2_outlined,
                  title: '${order.pharmacyName} · $dispatcherDistrict',
                  description:
                      '${dispatcherCargo(order)} · ${order.packCount} medicine packs',
                ),
                DispatcherPair('Required delivery', repository.deliverySlot),
              ],
            ),
          ),
          dispatcherGap,
          if (!ready)
            AppCard(
              child: Text(
                repository.assignment != null
                    ? 'Shipment already assigned.'
                    : 'Waiting for the warehouse to enqueue this shipment.',
              ),
            )
          else ...[
            Text('Vehicle & driver', style: text.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              child: Column(
                children: [
                  DispatcherDetail(
                    icon: Icons.local_shipping_outlined,
                    title: '$_vehicle · Cargo van',
                    description: 'Ambient-controlled · 15–25°C',
                  ),
                  if (!fits)
                    Text(
                      '$_vehicle has room for ${capacity.freeCartons} cartons '
                      'and ${capacity.freeKg} kg.',
                    )
                  else if (defaultVehicle) ...[
                    DispatcherPair(
                      'Payload after assignment',
                      '${(capacity.loadedKg + order.weightKg).toStringAsFixed(1)}'
                          ' / ${capacity.payloadLimitKg} kg',
                    ),
                    DispatcherPair(
                      'Carton capacity',
                      '${capacity.loadedCartons + order.cartons}'
                          ' / ${capacity.cartonLimit} cartons',
                    ),
                  ] else ...[
                    DispatcherPair(
                      'Payload available before assignment',
                      '${capacity.freeKg} kg',
                    ),
                    DispatcherPair(
                      'Cartons available before assignment',
                      '${capacity.freeCartons} cartons',
                    ),
                  ],
                ],
              ),
            ),
            dispatcherGap,
            const AppCard(
              child: Column(
                children: [
                  DispatcherDetail(
                    icon: Icons.person_outline,
                    title: dispatcherDriver,
                    description:
                        'Available · License verified · Shift ends 17:00',
                  ),
                  DispatcherPair('Assigned route', 'CE-04 · Cairo East'),
                ],
              ),
            ),
            dispatcherGap,
            Text('Vehicle selection', style: text.titleSmall),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final vehicle in demoVehicleCapacities.keys)
                  ChoiceChip(
                    label: Text(vehicle),
                    labelStyle: _vehicle == vehicle
                        ? const TextStyle(color: AppColors.onPrimary)
                        : null,
                    checkmarkColor: AppColors.onPrimary,
                    selected: _vehicle == vehicle,
                    onSelected: (_) => setState(() => _vehicle = vehicle),
                  ),
              ],
            ),
            dispatcherGap,
            AppCard(
              child: DispatcherDetail(
                icon: fits ? Icons.info_outline : Icons.warning_amber_outlined,
                title: fits
                    ? 'Route compatibility checked'
                    : 'Vehicle capacity exceeded',
                description: fits
                    ? 'No cold-chain items. The Nasr City stop fits Cairo East.'
                    : 'Choose a vehicle that can carry this shipment.',
              ),
            ),
          ],
        ],
      ),
    );
  }
}
