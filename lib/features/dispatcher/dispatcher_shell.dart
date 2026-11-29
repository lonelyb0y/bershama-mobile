import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_bottom_nav.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/role_shell.dart';

/// Base Logistics Dispatcher dashboard (screen 20 scaffolding).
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
    return RoleShell(
      title: 'Dispatcher',
      currentIndex: 0,
      items: const <AppNavItem>[
        AppNavItem(icon: Icons.local_shipping_outlined, label: 'Fleet'),
        AppNavItem(icon: Icons.list_alt_outlined, label: 'Queue'),
        AppNavItem(icon: Icons.map_outlined, label: 'Monitoring'),
        AppNavItem(icon: Icons.person_outline, label: 'Account'),
      ],
      onTap: (i) {
        final route = _routes[i];
        if (route == AppRoutes.dispatcherFleet) return;
        Navigator.of(context).pushNamed(route);
      },
      body: ListView(
        children: <Widget>[
          Text('Fleet control', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.lg),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(AppConstants.sharedVehicle, style: theme.textTheme.labelLarge),
                Text(AppConstants.sharedRouteName, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: 'Assignment queue',
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.assignmentQueue),
          ),
        ],
      ),
    );
  }
}
