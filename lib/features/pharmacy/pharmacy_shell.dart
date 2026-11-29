import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_bottom_nav.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/figma_screen_scaffold.dart';
import '../../core/widgets/status_chip.dart';

/// Screen 06 — Pharmacy Dashboard. Copy/values from Figma `11:11789`.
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
    return FigmaScreenScaffold(
      eyebrow: 'PHARMACY · DEMO WORKSPACE',
      title: 'Good morning, Mariam',
      subtitle: 'Al Shifa Pharmacy · Nasr City',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenInset,
          AppSpacing.lg,
          AppSpacing.screenInset,
          AppSpacing.xl,
        ),
        children: <Widget>[
          const Text(
            'YOUR PHARMACY, CONNECTED',
            style: TextStyle(fontSize: 14, color: AppColors.heroSubtitle),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Supply with confidence.',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          const Text(
            'Next delivery today · 12:15',
            style: TextStyle(fontSize: 14, color: AppColors.cyan),
          ),
          const SizedBox(height: AppSpacing.xl),
          const Row(
            children: <Widget>[
              FigmaKpi(
                label: 'Active orders',
                value: '03',
                caption: '1 arriving today',
              ),
              SizedBox(width: AppSpacing.md),
              FigmaKpi(
                label: 'This month',
                value: 'EGP 28.4k',
                caption: '8 orders placed',
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                'Arriving today',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              TextButton(
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.orderList),
                child: const Text('All orders'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            onTap: () =>
                Navigator.of(context).pushNamed(AppRoutes.orderTracking),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      AppConstants.sharedOrderId,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const StatusChip(
                      label: 'In transit',
                      color: AppColors.inTransit,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                const Text(
                  'Today, 09:15 · 3 items · 45 packs',
                  style: TextStyle(fontSize: 14, color: AppColors.slate),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  AppConstants.sharedOrderCod,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: 'Explore medicine catalog',
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.medicineCatalog),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: 0,
        items: const <AppNavItem>[
          AppNavItem(icon: Icons.home, label: 'Home'),
          AppNavItem(icon: Icons.medical_services_outlined, label: 'Catalog'),
          AppNavItem(icon: Icons.receipt_long_outlined, label: 'Orders'),
          AppNavItem(icon: Icons.person_outline, label: 'Account'),
        ],
        onTap: (i) {
          final route = _routes[i];
          if (route != AppRoutes.pharmacyDashboard) {
            Navigator.of(context).pushNamed(route);
          }
        },
      ),
    );
  }
}
