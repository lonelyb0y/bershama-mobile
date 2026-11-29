import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_app_bar.dart';
import '../../core/widgets/app_card.dart';
import '../../state/session_notifier.dart';

/// 05 Account & security. Shared from Account tab. Theme toggle (B.3).
/// **Sign out → 02**.
class AccountSecurityScreen extends StatelessWidget {
  const AccountSecurityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final session = context.watch<SessionNotifier>();
    final user = session.user;

    return Scaffold(
      appBar: const AppAppBar(title: 'Account & security'),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenInset),
        children: <Widget>[
          AppCard(
            child: Row(
              children: <Widget>[
                const CircleAvatar(child: Icon(Icons.person)),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(user?.name ?? 'Demo user', style: theme.textTheme.titleMedium),
                      Text(user?.email ?? 'demo@bershama.example', style: theme.textTheme.bodySmall),
                      Text(user?.role.title ?? '', style: theme.textTheme.labelSmall),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppCard(
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Dark theme'),
              subtitle: const Text('Light / dark (B.3)'),
              value: session.themeMode == ThemeMode.dark,
              onChanged: session.toggleDark,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const AppCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.lock_outline),
              title: Text('Security'),
              subtitle: Text('Demo account · no backend'),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          FilledButton.icon(
            icon: const Icon(Icons.logout),
            label: const Text('Sign out'),
            onPressed: () {
              context.read<SessionNotifier>().signOut();
              Navigator.of(context).pushNamedAndRemoveUntil(
                AppRoutes.signIn,
                (_) => false,
              );
            },
          ),
        ],
      ),
    );
  }
}
