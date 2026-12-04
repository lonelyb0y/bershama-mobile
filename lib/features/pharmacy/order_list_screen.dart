import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_search_bar.dart';
import '../../data/repositories/order_repository.dart';
import '../../models/order.dart';
import '../../models/order_status.dart';
import 'pharmacy_ui.dart';

enum _HistoryFilter { all, active, delivered }

class OrderListScreen extends StatefulWidget {
  const OrderListScreen({super.key});

  @override
  State<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends State<OrderListScreen> {
  String _query = '';
  _HistoryFilter _filter = _HistoryFilter.all;

  bool _isActive(Order order) =>
      order.status != OrderStatus.delivered &&
      order.status != OrderStatus.exception;

  @override
  Widget build(BuildContext context) {
    final history = context.watch<OrderRepository>().orders;
    final active = history.where(_isActive).length;
    final orders = history
        .where(
          (order) =>
              order.id.toLowerCase().contains(_query) &&
              switch (_filter) {
                _HistoryFilter.all => true,
                _HistoryFilter.active => _isActive(order),
                _HistoryFilter.delivered =>
                  order.status == OrderStatus.delivered,
              },
        )
        .toList();
    final text = Theme.of(context).textTheme;
    return PharmacyPage(
      title: 'Your orders',
      subtitle: 'Al Shifa Pharmacy · Procurement history',
      tab: 2,
      body: ListView.builder(
        padding: pharmacyInset,
        itemCount: orders.length + 2,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppSearchBar(
                  hint: 'Search by order number',
                  onChanged: (value) =>
                      setState(() => _query = value.trim().toLowerCase()),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    for (final (filter, label) in [
                      (_HistoryFilter.all, 'All orders'),
                      (_HistoryFilter.active, 'Active ($active)'),
                      (_HistoryFilter.delivered, 'Delivered'),
                    ])
                      ChoiceChip(
                        label: Text(label),
                        selected: filter == _filter,
                        onSelected: (_) => setState(() => _filter = filter),
                      ),
                  ],
                ),
                pharmacyGap,
              ],
            );
          }
          if (index == orders.length + 1) {
            return orders.isEmpty
                ? const Text('No matching orders.')
                : AppCard(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.info_outline,
                        color: AppColors.primaryBlue,
                      ),
                      title: const Text('Every delivery, documented'),
                      subtitle: Text(
                        '${orders.length} of ${history.length} sample orders shown · $active active',
                      ),
                    ),
                  );
          }
          final order = orders[index - 1];
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.contentGap),
            child: AppCard(
              onTap: () => Navigator.of(context).pushNamed(
                AppRoutes.orderTracking,
                arguments: AppRoutes.orderArgs(
                  order.id,
                  origin: AppRoutes.orderList,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(order.id, style: text.titleSmall)),
                      PharmacyOrderStatus(status: order.status),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    '${order.createdAtLabel} · ${order.itemCount} items · ${order.packCount} packs',
                    style: text.bodySmall,
                  ),
                  const Divider(),
                  PharmacyPair(
                    egp(order.totalEgp),
                    order.nextAction,
                    emphasis: true,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
