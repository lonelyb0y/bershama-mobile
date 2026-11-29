import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_bottom_nav.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/role_shell.dart';
import '../../core/widgets/status_chip.dart';
import '../../core/routes/app_routes.dart';

/// Base Pharmacy Manager dashboard (screen 06 scaffolding).
class PharmacyShell extends StatelessWidget {
  const PharmacyShell({super.key});

  static const List<String> _routes = <String>[
    AppRoutes.pharmacyDashboard,
    AppRoutes.medicineCatalog,
    AppRoutes.orderList,
    AppRoutes.account,
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return RoleShell(
      title: 'Pharmacy Manager',
      currentIndex: 0,
      items: const <AppNavItem>[
        AppNavItem(icon: Icons.home, label: 'Home'),
        AppNavItem(icon: Icons.medical_services_outlined, label: 'Catalog'),
        AppNavItem(icon: Icons.receipt_long_outlined, label: 'Orders'),
        AppNavItem(icon: Icons.person_outline, label: 'Account'),
      ],
      onTap: (i) {
        final route = _routes[i];
        if (route == AppRoutes.pharmacyDashboard) return;
        Navigator.of(context).pushNamed(route);
      },
      body: ListView(
        children: <Widget>[
          Text('Pharmacy Manager', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          Text(AppConstants.appName, style: theme.textTheme.bodySmall),
          const SizedBox(height: AppSpacing.lg),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(AppConstants.sharedOrderId, style: theme.textTheme.labelLarge),
                    const StatusChip(label: 'In transit', color: AppColors.inTransit),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '${AppConstants.sharedOrderPacks} packs · ${AppConstants.sharedOrderCod}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: 'Explore medicine catalog',
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.medicineCatalog),
          ),
        ],
      ),
    );
  }
}
