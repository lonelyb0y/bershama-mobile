import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_app_bar.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_error.dart';
import '../../core/widgets/app_loading.dart';
import '../../core/widgets/app_snack_bar.dart';
import '../../core/widgets/empty_state.dart';
import '../../data/repositories/notification_repository.dart';
import '../../models/app_notification.dart';

/// 04 Notifications. Shared from any role header bell. Dynamic list + empty.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final NotificationRepository _repo = NotificationRepository();
  late Future<List<AppNotification>> _future;

  @override
  void initState() {
    super.initState();
    _future = _repo.fetchAll();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(title: 'Notifications', showBell: false),
      body: FutureBuilder<List<AppNotification>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) return const AppLoading();
          if (snap.hasError) return AppError(onRetry: () => setState(() => _future = _repo.fetchAll()));
          final items = snap.data ?? const <AppNotification>[];
          if (items.isEmpty) return const EmptyState(title: 'No notifications', message: 'You are all caught up.');
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.screenInset),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, i) {
              final n = items[i];
              return AppCard(
                onTap: () => showAppSnackBar(context, n.title),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: n.read ? Colors.transparent : Theme.of(context).colorScheme.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: Theme.of(context).colorScheme.primary),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(n.title, style: Theme.of(context).textTheme.titleSmall),
                          Text(n.body, style: Theme.of(context).textTheme.bodySmall),
                          Text(n.timeLabel, style: Theme.of(context).textTheme.labelSmall),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
