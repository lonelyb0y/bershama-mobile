import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_bottom_nav.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/figma_screen_scaffold.dart' show FigmaKpi;
import '../../core/widgets/status_chip.dart';
import '../../data/repositories/order_repository.dart';
import 'dispatcher_ui.dart';

/// Screen 20 — Fleet control. Copy/values from Figma `11:12912`.
class DispatcherShell extends StatelessWidget {
  const DispatcherShell({super.key});

  static const List<String> _routes = <String>[
    AppRoutes.dispatcherFleet,
    AppRoutes.assignmentQueue,
    AppRoutes.shipmentMonitoring,
    AppRoutes.account,
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final repository = context.watch<OrderRepository>();
    const id = AppConstants.sharedOrderId;
    final order = repository.byId(id);
    final ready = order != null && canAssignShipment(repository, order);
    return DispatcherPage(
      title: 'Cairo fleet control',
      subtitle: 'Salma Nabil · Wednesday operations',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenInset,
          AppSpacing.lg,
          AppSpacing.screenInset,
          AppSpacing.xl,
        ),
        children: <Widget>[
          Row(
            children: <Widget>[
              const FigmaKpi(
                label: 'Vehicles on route',
                value: '08 / 12',
                caption: '4 available at hub',
              ),
              const SizedBox(width: AppSpacing.md),
              FigmaKpi(
                label: 'Pending dispatch',
                value: ready ? '01' : '00',
                caption: 'Shared demo queue',
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text('Live operations', style: theme.textTheme.titleMedium),
              const Text(
                '8 active routes',
                style: TextStyle(fontSize: 14, color: AppColors.primaryBlue),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'El Obour hub',
                  style: TextStyle(fontSize: 14, color: AppColors.ink),
                ),
                SizedBox(height: AppSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      'Heliopolis',
                      style: TextStyle(fontSize: 14, color: AppColors.ink),
                    ),
                    Text(
                      'Nasr City',
                      style: TextStyle(fontSize: 14, color: AppColors.ink),
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.sm),
                Text(
                  'CAIRO · SCHEMATIC / NOT FOR NAVIGATION',
                  style: TextStyle(fontSize: 10, color: AppColors.slate),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppCard(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        AppConstants.sharedShipmentId,
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      if (order != null)
                        Text(
                          '${order.pharmacyName} · ${dispatcherCargo(order)}',
                          style: theme.textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
                const StatusChip(label: 'Priority', color: AppColors.warning),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: 'Assignment queue',
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.assignmentQueue),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'Routes',
            variant: AppButtonVariant.secondary,
            onPressed: () =>
                openDispatcherOrder(context, AppRoutes.routePlan, id),
          ),
        ],
      ),
      navigation: AppBottomNav(
        currentIndex: 0,
        items: const <AppNavItem>[
          AppNavItem(icon: Icons.local_shipping_outlined, label: 'Fleet'),
          AppNavItem(icon: Icons.list_alt_outlined, label: 'Queue'),
          AppNavItem(icon: Icons.map_outlined, label: 'Monitoring'),
          AppNavItem(icon: Icons.person_outline, label: 'Account'),
        ],
        onTap: (i) {
          final route = _routes[i];
          if (route == AppRoutes.shipmentMonitoring) {
            openDispatcherOrder(context, route, id);
          } else if (route != AppRoutes.dispatcherFleet) {
            Navigator.of(context).pushNamed(route);
          }
        },
      ),
    );
  }
}
