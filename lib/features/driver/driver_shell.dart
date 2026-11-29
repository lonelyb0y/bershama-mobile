import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_bottom_nav.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/figma_screen_scaffold.dart';

/// Screen 25 — Today dashboard. Copy/values from Figma `11:13337`.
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
    return FigmaScreenScaffold(
      eyebrow: 'DRIVER · DEMO WORKSPACE',
      title: 'Let’s deliver, Ahmed',
      subtitle: 'Cairo East · CAI-214 · Shift ends 17:00',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenInset,
          AppSpacing.lg,
          AppSpacing.screenInset,
          AppSpacing.xl,
        ),
        children: <Widget>[
          const Text(
            'YOUR ROUTE TODAY · CE-04',
            style: TextStyle(fontSize: 14, color: AppColors.heroSubtitle),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('Next stop: Al Shifa', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          const Text(
            'Nasr City · ETA 12:15 · 6.8 km away',
            style: TextStyle(fontSize: 14, color: AppColors.cyan),
          ),
          const SizedBox(height: AppSpacing.xl),
          const Row(
            children: <Widget>[
              FigmaKpi(
                label: 'Stops completed',
                value: '1 / 3',
                caption: '2 remaining today',
              ),
              SizedBox(width: AppSpacing.md),
              FigmaKpi(
                label: 'Cash collected',
                value: 'EGP 2,180',
                caption: '1 signed receipt',
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text('Current delivery', style: theme.textTheme.titleMedium),
              TextButton(
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.assignedRoute),
                child: const Text('View route'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Al Shifa Pharmacy',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 4),
                Text(
                  '18 Abbas El Akkad St, Nasr City',
                  style: TextStyle(fontSize: 14, color: AppColors.slate),
                ),
                SizedBox(height: AppSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      'Order / shipment',
                      style: TextStyle(fontSize: 14, color: AppColors.slate),
                    ),
                    Text(
                      '#0842 / SH-1104-27',
                      style: TextStyle(fontSize: 14, color: AppColors.ink),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: 'Open current stop',
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.currentStop),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Trip: ${AppConstants.sharedVehicle} · ${AppConstants.sharedRouteName}',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: 0,
        items: const <AppNavItem>[
          AppNavItem(icon: Icons.today_outlined, label: 'Today'),
          AppNavItem(icon: Icons.route_outlined, label: 'Route'),
          AppNavItem(icon: Icons.location_on_outlined, label: 'Stop'),
          AppNavItem(icon: Icons.person_outline, label: 'Account'),
        ],
        onTap: (i) {
          final route = _routes[i];
          if (route != AppRoutes.driverDashboard) {
            Navigator.of(context).pushNamed(route);
          }
        },
      ),
    );
  }
}
