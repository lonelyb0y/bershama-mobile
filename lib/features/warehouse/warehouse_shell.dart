import 'package:flutter/material.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_bottom_nav.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/role_shell.dart';
import '../../core/widgets/status_chip.dart';

/// Base Warehouse / Hub Administrator dashboard (screen 14 scaffolding).
class WarehouseShell extends StatelessWidget {
  const WarehouseShell({super.key});

  static const List<String> _routes = <String>[
    AppRoutes.warehouseDashboard,
    AppRoutes.inventory,
    AppRoutes.incomingReceiving,
    AppRoutes.account,
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return RoleShell(
      title: 'Warehouse',
      currentIndex: 0,
      items: const <AppNavItem>[
        AppNavItem(icon: Icons.dashboard_outlined, label: 'Dashboard'),
        AppNavItem(icon: Icons.inventory_2_outlined, label: 'Inventory'),
        AppNavItem(icon: Icons.input_outlined, label: 'Receiving'),
        AppNavItem(icon: Icons.person_outline, label: 'Account'),
      ],
      onTap: (i) {
        final route = _routes[i];
        if (route == AppRoutes.warehouseDashboard) return;
        Navigator.of(context).pushNamed(route);
      },
      body: ListView(
        children: <Widget>[
          Text('Operational dashboard', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.lg),
          const AppCard(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text('Orders to pick'),
                StatusChip(label: '18', color: AppColors.pending),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                const Text('Cargo temperature'),
                Text('21.4°C', style: theme.textTheme.labelLarge),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: 'Inventory',
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.inventory),
          ),
        ],
      ),
    );
  }
}
