import 'package:flutter/material.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_bottom_nav.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/figma_screen_scaffold.dart';
import '../../core/widgets/status_chip.dart';

/// Screen 14 — Warehouse Operational Dashboard. Copy from Figma `11:12383`.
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
    return FigmaScreenScaffold(
      eyebrow: 'WAREHOUSE · DEMO WORKSPACE',
      title: 'El Obour operations',
      subtitle: 'Omar Mostafa · Shift 07:00–15:00',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenInset,
          AppSpacing.lg,
          AppSpacing.screenInset,
          AppSpacing.xl,
        ),
        children: <Widget>[
          const Row(
            children: <Widget>[
              FigmaKpi(
                label: 'Orders to pick',
                value: '18',
                caption: '6 priority orders',
              ),
              SizedBox(width: AppSpacing.md),
              FigmaKpi(
                label: 'Ready to dispatch',
                value: '07',
                caption: '3 vehicles scheduled',
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text('Fulfilment this week', style: theme.textTheme.titleMedium),
              const Text(
                '126 orders',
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
                  'Packed orders / day',
                  style: TextStyle(fontSize: 14, color: AppColors.slate),
                ),
                SizedBox(height: AppSpacing.sm),
                Text(
                  '+12% vs prior week',
                  style: TextStyle(fontSize: 14, color: AppColors.primaryBlue),
                ),
                SizedBox(height: AppSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text('Th  12', style: TextStyle(fontSize: 14)),
                    Text('Fr  16', style: TextStyle(fontSize: 14)),
                    Text('Sa  14', style: TextStyle(fontSize: 14)),
                    Text('Su  20', style: TextStyle(fontSize: 14)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text('Shift priorities', style: theme.textTheme.titleMedium),
              TextButton(
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.inventory),
                child: const Text('View all'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const AppCard(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Pick order #0842',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Al Shifa · 45 packs · Due 10:15',
                        style: TextStyle(fontSize: 14, color: AppColors.slate),
                      ),
                    ],
                  ),
                ),
                StatusChip(label: 'Priority', color: AppColors.warning),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: 'Inventory',
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.inventory),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: 0,
        items: const <AppNavItem>[
          AppNavItem(icon: Icons.dashboard_outlined, label: 'Dashboard'),
          AppNavItem(icon: Icons.inventory_2_outlined, label: 'Inventory'),
          AppNavItem(icon: Icons.input_outlined, label: 'Receiving'),
          AppNavItem(icon: Icons.person_outline, label: 'Account'),
        ],
        onTap: (i) {
          final route = _routes[i];
          if (route != AppRoutes.warehouseDashboard) {
            Navigator.of(context).pushNamed(route);
          }
        },
      ),
    );
  }
}
