import 'package:flutter/material.dart';

import '../../l10n/app_strings.dart';

import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/figma_screen_scaffold.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/repositories/order_repository.dart';
import '../../models/order_status.dart';
import 'warehouse_ui.dart';

/// Screen 14 — Warehouse Operational Dashboard. Copy from Figma `11:12383`.
class WarehouseShell extends StatelessWidget {
  const WarehouseShell({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final repository = context.watch<OrderRepository>();
    final order = repository.byId(AppConstants.sharedOrderId);
    final needsPicking = order?.lifecycle == OrderLifecycle.submitted;
    return FigmaScreenScaffold(
      eyebrow: 'WAREHOUSE · DEMO WORKSPACE',
      title: 'El Obour operations',
      subtitle: 'Omar Mostafa · Shift 07:00–15:00',
      showBack: true,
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
              FigmaKpi(
                label: 'Orders to pick',
                value: needsPicking ? '18' : '17',
                caption: '6 priority orders',
              ),
              const SizedBox(width: AppSpacing.md),
              FigmaKpi(
                label: 'Ready to dispatch',
                value:
                    order?.lifecycle == OrderLifecycle.prepared &&
                        !repository.queued
                    ? '08'
                    : '07',
                caption: '3 vehicles scheduled',
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            children: <Widget>[
              LText('Fulfilment this week', style: theme.textTheme.titleMedium),
              LText(
                '126 orders',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.brightness == Brightness.dark
                      ? theme.colorScheme.tertiary
                      : AppColors.primaryBlue,
                ),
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
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              LText('Shift priorities', style: theme.textTheme.titleMedium),
              TextButton(
                style: theme.brightness == Brightness.dark
                    ? TextButton.styleFrom(
                        foregroundColor: theme.colorScheme.tertiary,
                      )
                    : null,
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.inventory),
                child: const LText('View all'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (order != null)
            AppCard(
              onTap: () => Navigator.of(context).pushNamed(
                needsPicking ? AppRoutes.pickPack : AppRoutes.dispatchReady,
                arguments: AppRoutes.orderArgs(AppConstants.sharedOrderId),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          needsPicking
                              ? 'Pick order #0842'
                              : 'Review shipment #0842',
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          '${order.pharmacyName} · ${order.packCount} packs',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  StatusChip(
                    label: needsPicking
                        ? 'Priority'
                        : repository.queued &&
                              order.lifecycle == OrderLifecycle.prepared
                        ? 'Queued'
                        : order.lifecycle.label,
                    color: needsPicking
                        ? AppColors.warning
                        : AppColors.primaryBlue,
                  ),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            onTap: () =>
                Navigator.of(context).pushNamed(AppRoutes.incomingReceiving),
            child: const WarehouseCheck(
              icon: Icons.input_outlined,
              title: 'Receive ${AppConstants.sharedPoId}',
              description:
                  '3 SKUs · ${AppConstants.sharedPoPacks} packs expected',
              badge: Icon(Icons.chevron_right),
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
      bottomNavigationBar: const WarehouseNav(index: 0),
    );
  }
}
