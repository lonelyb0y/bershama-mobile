import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/routes/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/figma_screen_scaffold.dart';
import '../../data/mock/mock_users.dart';
import '../../state/session_notifier.dart';

/// 05 Account & security. Copy from Figma `11:11698`. Theme toggle + sign out.
class AccountSecurityScreen extends StatelessWidget {
  const AccountSecurityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final session = context.watch<SessionNotifier>();
    final user = session.user ?? mockUsers.first;
    final workplace = user.workplace.trim();

    return FigmaScreenScaffold(
      eyebrow: '${user.role.shortLabel} · DEMO WORKSPACE',
      title: 'Account & security',
      subtitle: 'Manage your professional workspace',
      showBack: true,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenInset,
          AppSpacing.lg,
          AppSpacing.screenInset,
          AppSpacing.xl,
        ),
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
                      Text(user.name, style: theme.textTheme.titleMedium),
                      Text(
                        workplace.isEmpty
                            ? user.role.title
                            : '${user.role.title} · $workplace',
                        style: theme.textTheme.bodySmall,
                      ),
                      if (user.email.trim().isNotEmpty)
                        Text(
                          user.email,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.slate,
                          ),
                        ),
                      const SizedBox(height: AppSpacing.sm),
                      const Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        children: <Widget>[
                          _Tag(
                            label: 'Verified account',
                            color: AppColors.delivered,
                          ),
                          _Tag(
                            label: 'Demo profile',
                            color: AppColors.primaryBlue,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text('Security', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.md),
          const AppCard(
            child: Column(
              children: <Widget>[
                _Row(title: 'Password', subtitle: 'Last changed 21 Oct 2026'),
                Divider(height: AppSpacing.xl),
                _Row(
                  title: 'Two-step verification',
                  subtitle: 'Authenticator app',
                  trailing: _Tag(label: 'Enabled', color: AppColors.delivered),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text('Workspace preferences', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              children: <Widget>[
                const _Row(
                  title: 'Language',
                  subtitle: 'English · Egypt (EGP)',
                ),
                const Divider(height: AppSpacing.xl),
                const _Row(
                  title: 'Notification preferences',
                  subtitle: 'Order and stock updates',
                ),
                const Divider(height: AppSpacing.xl),
                Material(
                  type: MaterialType.transparency,
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Dark theme'),
                    subtitle: const Text('Light / dark (B.3)'),
                    value: session.themeMode == ThemeMode.dark,
                    onChanged: session.toggleDark,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          OutlinedButton.icon(
            icon: const Icon(Icons.switch_account_outlined),
            label: const Text('Switch demo workspace'),
            onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(
              AppRoutes.roleSelection,
              ModalRoute.withName(AppRouter.dashboardFor(user.role)),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(
            icon: const Icon(Icons.logout),
            label: const Text('Sign out'),
            onPressed: () {
              context.read<SessionNotifier>().signOut();
              Navigator.of(context)
                  .pushNamedAndRemoveUntil(AppRoutes.signIn, (_) => false);
            },
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.title, required this.subtitle, this.trailing});
  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 14, color: AppColors.slate),
              ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}
