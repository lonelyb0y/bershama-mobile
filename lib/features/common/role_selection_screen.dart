import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_router.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_logo.dart';
import '../../data/mock/mock_users.dart';
import '../../models/app_user.dart';
import '../../models/role.dart';
import '../../state/session_notifier.dart';

/// 03 Role selection. Choose one of four workspaces → role dashboard.
class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const AppLogo(height: 28),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenInset),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Choose your workspace', style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              Text('Continue as chosen role', style: theme.textTheme.bodySmall),
              const SizedBox(height: AppSpacing.lg),
              Expanded(
                child: ListView.separated(
                  itemCount: Role.values.length,
                  separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
                  itemBuilder: (context, i) {
                    final role = Role.values[i];
                    final demo = _demoFor(role);
                    return AppCard(
                      onTap: () => _continue(context, demo),
                      child: Row(
                        children: <Widget>[
                          CircleAvatar(child: Icon(_iconFor(role))),
                          const SizedBox(width: AppSpacing.lg),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(role.title, style: theme.textTheme.titleMedium),
                                Text(
                                  demo.workplace.isEmpty ? demo.name : '${demo.name} · ${demo.workplace}',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  AppUser _demoFor(Role role) =>
      mockUsers.firstWhere((u) => u.role == role, orElse: () => AppUser(name: 'Demo', email: 'demo@bershama.example', role: role));

  IconData _iconFor(Role role) => switch (role) {
        Role.pharmacyManager => Icons.local_pharmacy_outlined,
        Role.warehouseAdmin => Icons.warehouse_outlined,
        Role.dispatcher => Icons.local_shipping_outlined,
        Role.driver => Icons.badge_outlined,
      };

  void _continue(BuildContext context, AppUser user) {
    context.read<SessionNotifier>().signIn(user);
    Navigator.of(context).pushReplacementNamed(AppRouter.dashboardFor(user.role));
  }
}
