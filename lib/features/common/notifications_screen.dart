import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_error.dart';
import '../../core/widgets/app_loading.dart';
import '../../core/widgets/app_snack_bar.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/figma_screen_scaffold.dart';
import '../../data/repositories/notification_repository.dart';
import '../../models/app_notification.dart';

/// 04 Notifications. Figma `11:11613`: All (5) / Orders / Stock / System,
/// "Mark all as read", "Today", exact mock items. Shared from any role bell.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final NotificationRepository _repo = NotificationRepository();
  late Future<List<AppNotification>> _future;
  List<AppNotification> _items = const <AppNotification>[];
  String _filter = 'All';

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<AppNotification>> _load() async {
    final items = await _repo.fetchAll();
    if (mounted) setState(() => _items = items);
    return items;
  }

  List<AppNotification> get _visible {
    return switch (_filter) {
      'Orders' =>
        _items
            .where((n) => n.body.contains('#') || n.body.contains('SH-'))
            .toList(),
      'Stock' =>
        _items
            .where(
              (n) =>
                  n.body.toLowerCase().contains('batch') ||
                  n.title.toLowerCase().contains('receiving'),
            )
            .toList(),
      'System' =>
        _items
            .where((n) => n.timeLabel.toLowerCase().contains('alert'))
            .toList(),
      _ => _items,
    };
  }

  @override
  Widget build(BuildContext context) {
    return FigmaScreenScaffold(
      eyebrow: 'PHARMACY · DEMO WORKSPACE',
      title: 'Notifications',
      subtitle: 'Your operation, up to date',
      body: FutureBuilder<List<AppNotification>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const AppLoading();
          }
          if (snap.hasError) {
            return AppError(onRetry: () => setState(() => _future = _load()));
          }
          final visible = _visible;
          return Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenInset,
                  AppSpacing.lg,
                  AppSpacing.screenInset,
                  0,
                ),
                child: Row(
                  children: <Widget>[
                    for (final f in const <String>[
                      'All',
                      'Orders',
                      'Stock',
                      'System',
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.sm),
                        child: ChoiceChip(
                          label: Text(
                            f == 'All' ? 'All (${_items.length})' : f,
                          ),
                          selected: _filter == f,
                          onSelected: (_) => setState(() => _filter = f),
                        ),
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
                    const Text(
                      'Today',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _items = _items
                              .map((n) => n.copyWith(read: true))
                              .toList();
                        });
                        showAppSnackBar(
                          context,
                          'All notifications marked as read',
                        );
                      },
                      child: const Text('Mark all as read'),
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
                                    color: n.read
                                        ? Colors.transparent
                                        : AppColors.primaryBlue,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.primaryBlue,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        n.title,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        n.body,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                      const SizedBox(height: AppSpacing.sm),
                                      Text(
                                        n.timeLabel,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.primaryBlue,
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
          );
        },
      ),
    );
  }
}
