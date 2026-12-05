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
import '../../data/repositories/order_repository.dart';
import 'pharmacy_ui.dart';

/// Screen 06 — Pharmacy Dashboard. Copy/values from Figma `11:11789`.
class PharmacyShell extends StatelessWidget {
  const PharmacyShell({super.key});

  @override
  Widget build(BuildContext context) {
    final order = context.watch<OrderRepository>().byId(
      AppConstants.sharedOrderId,
    );
    final text = Theme.of(context).textTheme;
    return FigmaScreenScaffold(
      eyebrow: 'PHARMACY · DEMO WORKSPACE',
      title: 'Good morning, Mariam',
      subtitle: 'Al Shifa Pharmacy · Nasr City',
      showBack: true,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenInset,
          AppSpacing.lg,
          AppSpacing.screenInset,
          AppSpacing.xl,
        ),
        children: <Widget>[
          DecoratedBox(
            decoration: const BoxDecoration(color: AppColors.darkBlue),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'YOUR PHARMACY, CONNECTED',
                    style: text.labelLarge?.copyWith(
                      color: AppColors.heroSubtitle,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Supply with confidence.',
                    style: text.titleLarge?.copyWith(color: AppColors.white),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Demo wholesale procurement',
                    style: text.bodyMedium?.copyWith(color: AppColors.cyan),
                  ),
                ],
              ),
            ),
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
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              LText(
                'Arriving today',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              TextButton(
                style: Theme.of(context).brightness == Brightness.dark
                    ? TextButton.styleFrom(
                        foregroundColor: Theme.of(context).colorScheme.tertiary,
                      )
                    : null,
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.orderList),
                child: const LText('All orders'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (order != null)
            AppCard(
              onTap: () => Navigator.of(context).pushNamed(
                AppRoutes.orderTracking,
                arguments: AppRoutes.orderArgs(AppConstants.sharedOrderId),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Expanded(child: Text(order.id, style: text.titleSmall)),
                      PharmacyOrderStatus(status: order.status),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    '${order.createdAtLabel} · ${order.itemCount} items · ${order.packCount} packs',
                    style: text.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(egp(order.totalEgp), style: text.titleMedium),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.lg),
          LText('Quick replenishment', style: text.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LText('Reorder your essentials', style: text.titleSmall),
                const SizedBox(height: AppSpacing.sm),
                const Text('Panadol, Augmentin & Glucophage'),
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  label: 'Explore medicine catalog',
                  onPressed: () =>
                      Navigator.of(context)
                          .pushNamed(AppRoutes.medicineCatalog),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: const PharmacyNav(index: 0),
    );
  }
}
