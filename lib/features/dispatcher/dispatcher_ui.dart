import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/figma_screen_scaffold.dart';
import '../../data/repositories/order_repository.dart';
import '../../models/order.dart';
import '../../models/order_status.dart';

const dispatcherInset = EdgeInsets.all(AppSpacing.screenInset);
const dispatcherGap = SizedBox(height: AppSpacing.contentGap);
const dispatcherDistrict = 'Nasr City';
const dispatcherDriver = 'Ahmed Hassan';
const dispatcherAlternateVehicle = 'CAI-306';

Order? dispatcherOrder(OrderRepository repository, String? id) =>
    id != null && id == AppConstants.sharedOrderId ? repository.byId(id) : null;

bool canAssignShipment(OrderRepository repository, Order order) =>
    order.lifecycle == OrderLifecycle.prepared &&
    repository.queued &&
    repository.assignment == null;

String dispatcherOrderRef(Order order) => '#${order.id.split('-').last}';

String dispatcherCargo(Order order) =>
    '${order.cartons} cartons · ${order.weightKg.toStringAsFixed(1)} kg';

void openDispatcherOrder(
  BuildContext context,
  String route,
  String id, {
  bool replace = false,
}) {
  final navigator = Navigator.of(context);
  final arguments = AppRoutes.orderArgs(id);
  if (replace) {
    navigator.pushReplacementNamed(route, arguments: arguments);
  } else {
    navigator.pushNamed(route, arguments: arguments);
  }
}

class DispatcherPage extends StatelessWidget {
  const DispatcherPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.body,
    this.action,
    this.navigation,
  });

  final String title;
  final String subtitle;
  final Widget body;
  final Widget? action;
  final Widget? navigation;

  @override
  Widget build(BuildContext context) => FigmaScreenScaffold(
    eyebrow: 'DISPATCHER · DEMO WORKSPACE',
    title: title,
    subtitle: subtitle,
    showBack: true,
    body: Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: body,
    ),
    bottomNavigationBar: action == null
        ? navigation
        : ColoredBox(
            color: Theme.of(context).colorScheme.surface,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenInset,
                  vertical: AppSpacing.sm,
                ),
                child: SizedBox(width: double.infinity, child: action),
              ),
            ),
          ),
  );
}

class DispatcherNotFound extends StatelessWidget {
  const DispatcherNotFound({super.key});

  @override
  Widget build(BuildContext context) => DispatcherPage(
    title: 'Shipment not found',
    subtitle: 'El Obour hub',
    body: ListView(
      padding: dispatcherInset,
      children: const [
        Text('Open the shared demo shipment from fleet control or the queue.'),
      ],
    ),
    action: AppButton(
      label: 'Go back',
      onPressed: () {
        final navigator = Navigator.of(context);
        if (navigator.canPop()) {
          navigator.pop();
        } else {
          navigator.pushReplacementNamed(AppRoutes.dispatcherFleet);
        }
      },
    ),
  );
}

class DispatcherPair extends StatelessWidget {
  const DispatcherPair(this.label, this.value, {super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(child: Text(label, style: text.bodySmall)),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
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

class DispatcherDetail extends StatelessWidget {
  const DispatcherDetail({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.infoTint,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Icon(icon, color: AppColors.primaryBlue, size: 20),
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
        ],
      ),
    );
  }
}
