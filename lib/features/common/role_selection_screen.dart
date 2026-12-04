import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/figma_screen_scaffold.dart';
import '../../data/mock/mock_users.dart';
import '../../models/app_user.dart';
import '../../models/role.dart';
import '../../state/session_notifier.dart';

/// 03 Role selection. Copy from Figma `11:11552`: "Choose your workspace",
/// "One connected operation. Four focused roles.", 4 demo workspaces.
class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  static const Map<Role, String> _descriptions = <Role, String>{
    Role.pharmacyManager: 'Browse, order and track supply',
    Role.warehouseAdmin: 'Receive, manage and dispatch stock',
    Role.dispatcher: 'Assign shipments and oversee routes',
    Role.driver: 'Navigate, deliver and confirm receipt',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final ink = dark ? colors.onSurface : AppColors.ink;
    final slate = dark ? colors.onSurfaceVariant : AppColors.slate;
    final accent = dark ? colors.tertiary : AppColors.primaryBlue;
    return FigmaScreenScaffold(
      eyebrow: 'COMMON · DEMO WORKSPACE',
      title: 'Choose your workspace',
      subtitle: 'One connected operation. Four focused roles.',
      showBack: true,
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenInset,
              AppSpacing.lg,
              AppSpacing.screenInset,
              0,
            ),
            child: Text(
              'Demo access includes all four roles. Each workspace shows a different stage of the same order.',
              style: TextStyle(fontSize: 14, color: slate),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenInset,
              ),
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
                            Text(
                              role.title,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              _descriptions[role] ?? '',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              demo.workplace.isEmpty
                                  ? demo.name
                                  : '${demo.name} · ${demo.workplace}',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(color: accent),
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
          Padding(
            padding: const EdgeInsets.all(AppSpacing.screenInset),
            child: Column(
              children: <Widget>[
                Text(
                  'Permissions follow your role',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Demo role switching is for review only. Production access is organization controlled.',
                  style: TextStyle(fontSize: 14, color: slate),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  AppUser _demoFor(Role role) => mockUsers.firstWhere(
    (u) => u.role == role,
    orElse: () =>
        AppUser(name: 'Demo', email: 'demo@bershama.example', role: role),
  );

  IconData _iconFor(Role role) => switch (role) {
    Role.pharmacyManager => Icons.local_pharmacy_outlined,
    Role.warehouseAdmin => Icons.warehouse_outlined,
    Role.dispatcher => Icons.local_shipping_outlined,
    Role.driver => Icons.badge_outlined,
  };

  void _continue(BuildContext context, AppUser user) {
    context.read<SessionNotifier>().signIn(user);
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRouter.dashboardFor(user.role), (_) => false);
  }
}
