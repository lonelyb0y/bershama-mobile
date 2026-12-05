import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_snack_bar.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/figma_screen_scaffold.dart';
import '../../data/repositories/notification_repository.dart';
import '../../data/repositories/order_repository.dart';
import '../../l10n/app_strings.dart';
import '../../models/app_notification.dart';

/// 04 Notifications. Live demo order updates and offline stock fixtures.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  static const _repo = NotificationRepository();
  final Set<String> _readIds = {};
  String _filter = 'All';

  List<AppNotification> _visible(List<AppNotification> items) {
    return switch (_filter) {
      'Orders' =>
        items
            .where((n) => n.body.contains('#') || n.body.contains('SH-'))
            .toList(),
      'Stock' =>
        items
            .where(
              (n) =>
                  n.timeLabel.endsWith('Stock alert') ||
                  n.title == 'Receiving complete',
            )
            .toList(),
      'System' =>
        items
            .where((n) => n.timeLabel.toLowerCase().contains('alert'))
            .toList(),
      _ => items,
    };
  }

  @override
  Widget build(BuildContext context) {
    final sharedOrder = context.watch<OrderRepository>().byId(
      AppConstants.sharedOrderId,
    );
    final items = _repo.noticesFor(sharedOrder);
    final visible = _visible(items);
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final accent = dark ? theme.colorScheme.tertiary : AppColors.primaryBlue;
    return FigmaScreenScaffold(
      eyebrow: 'PHARMACY · DEMO WORKSPACE',
      title: 'Notifications',
      subtitle: 'Your operation, up to date',
      showBack: true,
      showNotifications: false,
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenInset,
              AppSpacing.lg,
              AppSpacing.screenInset,
              0,
            ),
            child: Wrap(
              spacing: AppSpacing.sm,
              children: <Widget>[
                for (final f in const <String>[
                  'All',
                  'Orders',
                  'Stock',
                  'System',
                ])
                  ChoiceChip(
                    label: Text(
                      f == 'All'
                          ? context.tr(
                              'All ({count})',
                              values: {'count': '${items.length}'},
                            )
                          : context.tr(f),
                    ),
                    selected: _filter == f,
                    onSelected: (_) => setState(() => _filter = f),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenInset,
              AppSpacing.lg,
              AppSpacing.screenInset,
              AppSpacing.sm,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  context.tr('Today'),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextButton(
                  style: dark
                      ? TextButton.styleFrom(foregroundColor: accent)
                      : null,
                  onPressed: () {
                    setState(() {
                      _readIds.addAll(items.map((n) => n.id));
                    });
                    showAppSnackBar(
                      context,
                      'All notifications marked as read',
                    );
                  },
                  child: Text(context.tr('Mark all as read')),
                ),
              ],
            ),
          ),
          Expanded(
            child: visible.isEmpty
                ? const EmptyState(
                    title: 'Nothing here',
                    message: 'No notifications in this category.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screenInset,
                    ),
                    itemCount: visible.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, i) {
                      final n = visible[i];
                      return AppCard(
                        onTap: () => showAppSnackBar(context, n.title),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Container(
                              margin: const EdgeInsets.only(top: 6),
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: n.read || _readIds.contains(n.id)
                                    ? Colors.transparent
                                    : accent,
                                shape: BoxShape.circle,
                                border: Border.all(color: accent),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    context.tr(n.title),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    context.tr(n.body),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Text(
                                    context.tr(n.timeLabel),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: accent,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
