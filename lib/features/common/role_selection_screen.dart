import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/figma_screen_scaffold.dart';
import '../../data/mock/mock_users.dart';
import '../../l10n/app_strings.dart';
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
      title: context.tr('Choose your workspace'),
      subtitle: context.tr('One connected operation. Four focused roles.'),
      showBack: true,
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenInset),
        children: <Widget>[
          Text(
            context.tr(
              'Demo access includes all four roles. Each workspace shows a different stage of the same order.',
            ),
            style: TextStyle(fontSize: 14, color: slate),
          ),
          const SizedBox(height: AppSpacing.md),
          for (final role in Role.values) ...[
            Builder(
              builder: (context) {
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
                              context.tr(role.title),
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              context.tr(_descriptions[role] ?? ''),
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
                      Icon(
                        Directionality.of(context) == TextDirection.rtl
                            ? Icons.chevron_left
                            : Icons.chevron_right,
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          Text(
            context.tr('Permissions follow your role'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: ink,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            context.tr(
              'Demo role switching is for review only. Production access is organization controlled.',
            ),
            style: TextStyle(fontSize: 14, color: slate),
            textAlign: TextAlign.center,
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
    final profile = ModalRoute.of(context)?.settings.arguments;
    final selectedUser = profile is AppUser
        ? AppUser(
            name: profile.name,
            email: profile.email,
            role: user.role,
            workplace: profile.workplace,
            id: profile.id,
          )
        : user;
    context.read<SessionNotifier>().signIn(selectedUser);
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRouter.dashboardFor(user.role), (_) => false);
  }
}
