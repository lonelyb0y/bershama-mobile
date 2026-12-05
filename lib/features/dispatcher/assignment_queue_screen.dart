import 'package:flutter/material.dart';

import '../../l10n/app_strings.dart';

import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_bottom_nav.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_search_bar.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/repositories/order_repository.dart';
import '../../models/order_status.dart';
import 'dispatcher_ui.dart';

enum _QueueTab {
  unassigned('Unassigned'),
  assigned('Assigned'),
  priority('Priority');

  const _QueueTab(this.label);
  final String label;
}

class AssignmentQueueScreen extends StatefulWidget {
  const AssignmentQueueScreen({super.key});

  @override
  State<AssignmentQueueScreen> createState() => _AssignmentQueueScreenState();
}

class _AssignmentQueueScreenState extends State<AssignmentQueueScreen> {
  String _query = '';
  _QueueTab _tab = _QueueTab.unassigned;

  @override
  Widget build(BuildContext context) {
    final repository = context.watch<OrderRepository>();
    const id = AppConstants.sharedOrderId;
    const shipment = AppConstants.sharedShipmentId;
    final order = repository.byId(id);
    final assigned = repository.assignment != null;
    final ready = order != null && canAssignShipment(repository, order);
    final released = assigned && order?.lifecycle != OrderLifecycle.prepared;
    final destination = '${order?.pharmacyName} · $dispatcherDistrict';
    final matchesTab = switch (_tab) {
      _QueueTab.unassigned => !assigned,
      _QueueTab.assigned => assigned,
      _QueueTab.priority => !assigned,
    };
    final matchesQuery = '$shipment $destination $id'.toLowerCase().contains(
      _query,
    );
    final text = Theme.of(context).textTheme;
    return DispatcherPage(
      title: 'Pending deliveries',
      subtitle:
          '${ready ? '1 shipment ready' : '0 shipments ready'} · El Obour hub',
      navigation: AppBottomNav(
        currentIndex: 1,
        items: const [
          AppNavItem(icon: Icons.dashboard_outlined, label: 'Fleet'),
          AppNavItem(icon: Icons.local_shipping_outlined, label: 'Deliveries'),
          AppNavItem(icon: Icons.map_outlined, label: 'Routes'),
          AppNavItem(icon: Icons.person_outline, label: 'Account'),
        ],
        onTap: (index) {
          switch (index) {
            case 0:
              Navigator.of(context).pushNamed(AppRoutes.dispatcherFleet);
            case 2:
              openDispatcherOrder(context, AppRoutes.routePlan, id);
            case 3:
              Navigator.of(context).pushNamed(AppRoutes.account);
          }
        },
      ),
      body: ListView(
        padding: dispatcherInset,
        children: [
          AppSearchBar(
            hint: 'Search shipment or destination',
            onChanged: (value) =>
                setState(() => _query = value.trim().toLowerCase()),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              for (final tab in _QueueTab.values)
                ChoiceChip(
                  label: LText(tab.label),
                  labelStyle: tab == _tab
                      ? const TextStyle(color: AppColors.onPrimary)
                      : null,
                  checkmarkColor: AppColors.onPrimary,
                  selected: tab == _tab,
                  onSelected: (_) {
                    FocusScope.of(context).unfocus();
                    setState(() => _tab = tab);
                  },
                ),
            ],
          ),
          dispatcherGap,
          if (order != null && matchesTab && matchesQuery)
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(shipment, style: text.titleSmall),
                      StatusChip(
                        label: assigned ? 'Assigned' : 'Priority',
                        color: assigned
                            ? AppColors.confirmed
                            : AppColors.warning,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(destination, style: text.titleSmall),
                  Text(
                    'Order ${dispatcherOrderRef(order)} · '
                    '${dispatcherCargo(order)} · Ambient',
                    style: text.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(repository.deliverySlot, style: text.bodySmall),
                  if (ready || assigned)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => openDispatcherOrder(
                          context,
                          ready
                              ? AppRoutes.shipmentAssignment
                              : released
                              ? AppRoutes.shipmentMonitoring
                              : AppRoutes.routePlan,
                          id,
                        ),
                        child: Text(
                          ready
                              ? 'Assign shipment'
                              : released
                              ? 'Monitor shipment'
                              : 'View route plan',
                        ),
                      ),
                    )
                  else ...[
                    const SizedBox(height: AppSpacing.sm),
                    LText('Waiting for warehouse', style: text.labelLarge),
                  ],
                ],
              ),
            )
          else
            const EmptyState(title: 'No matching shipments'),
          dispatcherGap,
          LText('Demo queue · Warehouse handoff', style: text.bodySmall),
        ],
      ),
    );
  }
}
