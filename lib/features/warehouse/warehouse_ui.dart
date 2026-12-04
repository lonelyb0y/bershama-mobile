import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_bottom_nav.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/figma_screen_scaffold.dart';
import '../../data/repositories/order_repository.dart';
import '../../models/order_status.dart';

const warehouseInset = EdgeInsets.all(AppSpacing.screenInset);
const warehouseGap = SizedBox(height: AppSpacing.contentGap);
String stockCount(int count) =>
    AppConstants.formatEgp(count).split(' ').last.split('.').first;

class WarehousePage extends StatelessWidget {
  const WarehousePage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.body,
    this.action,
    this.tab,
  });

  final String title;
  final String subtitle;
  final Widget body;
  final Widget? action;
  final int? tab;

  @override
  Widget build(BuildContext context) => FigmaScreenScaffold(
    eyebrow: 'WAREHOUSE · DEMO WORKSPACE',
    title: title,
    subtitle: subtitle,
    showBack: true,
    body: Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: body,
    ),
    bottomNavigationBar: action == null && tab == null
        ? null
        : SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (action case final action?)
                  ColoredBox(
                    color: Theme.of(context).colorScheme.surface,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.screenInset,
                        vertical: AppSpacing.sm,
                      ),
                      child: action,
                    ),
                  ),
                if (tab case final tab?) WarehouseNav(index: tab),
              ],
            ),
          ),
  );
}

class WarehouseNav extends StatelessWidget {
  const WarehouseNav({super.key, required this.index});
  final int index;

  @override
  Widget build(BuildContext context) => AppBottomNav(
    currentIndex: index,
    items: [
      const AppNavItem(icon: Icons.dashboard_outlined, label: 'Overview'),
      const AppNavItem(icon: Icons.inventory_2_outlined, label: 'Inventory'),
      index == 0
          ? const AppNavItem(icon: Icons.input_outlined, label: 'Receiving')
          : const AppNavItem(icon: Icons.qr_code_scanner, label: 'Orders'),
      const AppNavItem(icon: Icons.person_outline, label: 'Account'),
    ],
    onTap: (i) {
      if (i == index) return;
      if (i == 2 && index != 0) {
        const id = AppConstants.sharedOrderId;
        final order = context.read<OrderRepository>().byId(id);
        Navigator.of(context).pushNamed(
          order?.lifecycle == OrderLifecycle.submitted
              ? AppRoutes.pickPack
              : AppRoutes.dispatchReady,
          arguments: AppRoutes.orderArgs(id),
        );
        return;
      }
      Navigator.of(context).pushNamed(
        const [
          AppRoutes.warehouseDashboard,
          AppRoutes.inventory,
          AppRoutes.incomingReceiving,
          AppRoutes.account,
        ][i],
      );
    },
  );
}

class WarehouseUnavailable extends StatelessWidget {
  const WarehouseUnavailable({
    super.key,
    required this.title,
    required this.message,
    required this.route,
  });
  final String title;
  final String message;
  final String route;

  @override
  Widget build(BuildContext context) => WarehousePage(
    title: title,
    subtitle: 'El Obour warehouse',
    body: ListView(padding: warehouseInset, children: [Text(message)]),
    action: AppButton(
      label: 'Go back',
      onPressed: () {
        if (Navigator.canPop(context)) {
          Navigator.of(context).pop();
        } else {
          Navigator.of(context).pushReplacementNamed(route);
        }
      },
    ),
  );
}

class WarehousePair extends StatelessWidget {
  const WarehousePair(this.label, this.value, {super.key});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: text.bodySmall)),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            flex: 2,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: text.labelLarge,
            ),
          ),
        ],
      ),
    );
  }
}

class WarehouseNote extends StatelessWidget {
  const WarehouseNote(this.title, this.message, {super.key});
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.infoTint,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.info_outline, color: AppColors.primaryBlue),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: text.titleSmall?.copyWith(color: AppColors.ink),
                  ),
                  Text(
                    message,
                    style: text.bodySmall?.copyWith(color: AppColors.ink),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WarehouseCheck extends StatelessWidget {
  const WarehouseCheck({
    super.key,
    required this.title,
    required this.description,
    required this.badge,
    this.icon = Icons.check_circle_outline,
  });
  final String title;
  final String description;
  final Widget badge;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.infoTint,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Icon(icon, color: AppColors.primaryBlue),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: text.titleSmall),
              Text(description, style: text.bodySmall),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        badge,
      ],
    );
  }
}

Future<bool> confirmWarehouseAction(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        scrollable: true,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;
