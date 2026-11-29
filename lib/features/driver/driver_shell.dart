import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_bottom_nav.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/role_shell.dart';

/// Base Delivery Driver dashboard (screen 25 scaffolding).
class DriverShell extends StatelessWidget {
  const DriverShell({super.key});

  static const List<String> _routes = <String>[
    AppRoutes.driverDashboard,
    AppRoutes.assignedRoute,
    AppRoutes.currentStop,
    AppRoutes.account,
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return RoleShell(
      title: 'Driver',
      currentIndex: 0,
      items: const <AppNavItem>[
        AppNavItem(icon: Icons.today_outlined, label: 'Today'),
        AppNavItem(icon: Icons.route_outlined, label: 'Route'),
        AppNavItem(icon: Icons.location_on_outlined, label: 'Stop'),
        AppNavItem(icon: Icons.person_outline, label: 'Account'),
      ],
      onTap: (i) {
        final route = _routes[i];
        if (route == AppRoutes.driverDashboard) return;
        Navigator.of(context).pushNamed(route);
      },
      body: ListView(
        children: <Widget>[
          Text('Today', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          Text('${AppConstants.sharedVehicle} · ${AppConstants.sharedRouteName}', style: theme.textTheme.bodySmall),
          const SizedBox(height: AppSpacing.lg),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Next stop', style: theme.textTheme.bodySmall),
                Text(AppConstants.sharedOrderCod, style: theme.textTheme.labelLarge),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: 'Open current stop',
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.currentStop),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'View route',
            variant: AppButtonVariant.secondary,
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.assignedRoute),
          ),
        ],
      ),
    );
  }
}
