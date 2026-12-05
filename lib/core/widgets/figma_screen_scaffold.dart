import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/assistant/demo_helper_sheet.dart';
import '../../l10n/app_strings.dart';
import '../../state/session_notifier.dart';
import '../constants/app_constants.dart';
import '../routes/app_routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Shared screen chrome from the Figma mobile screens: dark navy hero
/// (eyebrow + title + subtitle + date), themed body, 68 px bottom nav.
///
/// Figma facts used here: root background `#F4F7FB`; hero text white,
/// eyebrow `#36A9E1`, subtitle `#BED2EC`, date `#A6B6CF`, ink `#14243D`,
/// metadata `#65758B`; 20 px inset · 14 px gap; radius 12/16.
class FigmaScreenScaffold extends StatelessWidget {
  const FigmaScreenScaffold({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    this.date = '04 NOV 2026',
    this.body,
    this.bottomNavigationBar,
    this.trailing,
    this.heroColor = AppColors.navy,
    this.showBack = false,
    this.showNotifications = true,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final String date;
  final Widget? body;
  final Widget? bottomNavigationBar;
  final Widget? trailing;
  final Color heroColor;
  final bool showBack;
  final bool showNotifications;

  @override
  Widget build(BuildContext context) {
    final routeName = ModalRoute.of(context)?.settings.name;
    final canHelp =
        const {
          AppRoutes.pharmacyDashboard,
          AppRoutes.warehouseDashboard,
          AppRoutes.dispatcherFleet,
          AppRoutes.driverDashboard,
        }.contains(routeName) &&
        (context.watch<SessionNotifier?>()?.isSignedIn ?? false);
    final canNotify =
        showNotifications &&
        routeName != AppRoutes.notifications &&
        routeName != AppRoutes.signIn &&
        routeName != AppRoutes.roleSelection;
    final keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;
    final canGoBack = showBack && Navigator.canPop(context);
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) => Column(
          children: <Widget>[
            // Reserve the usable space for the focused field on short phones.
            // Keep the body in the same slot so focus and scroll state survive.
            if (keyboardOpen && constraints.maxHeight < 160)
              const SizedBox.shrink()
            else
              _Hero(
                eyebrow: eyebrow,
                title: title,
                subtitle: subtitle,
                date: date,
                trailing: trailing,
                color: heroColor,
                showBack: canGoBack,
                showNotifications: canNotify,
                showHelp: canHelp,
                compact:
                    (keyboardOpen && constraints.maxHeight < 300) ||
                    (constraints.maxHeight < 560 &&
                        MediaQuery.textScalerOf(context).scale(16) > 24),
              ),
            Expanded(child: body ?? const SizedBox.shrink()),
          ],
        ),
      ),
      bottomNavigationBar: keyboardOpen ? null : bottomNavigationBar,
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.date,
    this.trailing,
    required this.color,
    required this.showBack,
    required this.showNotifications,
    required this.showHelp,
    required this.compact,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final String date;
  final Widget? trailing;
  final Color color;
  final bool showBack;
  final bool showNotifications;
  final bool showHelp;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return ColoredBox(
        color: color,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenInset,
            ),
            child: SizedBox(
              height: AppSpacing.actionHeight,
              child: Row(
                children: [
                  if (showBack) const BackButton(color: AppColors.white),
                  Expanded(
                    child: Text(
                      context.tr(title),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(color: AppColors.white),
                    ),
                  ),
                  if (showHelp) const _HelpAction(),
                  if (showNotifications) const _NotificationsAction(),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return Container(
      width: double.infinity,
      // Figma: full-bleed dark bar (no rounded corners).
      decoration: BoxDecoration(color: color),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenInset,
            AppSpacing.md,
            AppSpacing.screenInset,
            AppSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    flex: 2,
                    child: Text(
                      context.tr(eyebrow).toUpperCase(),
                      style: const TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.cyan,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                  if (date.isNotEmpty) ...[
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        context.tr(date),
                        textAlign: TextAlign.end,
                        style: const TextStyle(
                          fontFamily: AppTypography.fontFamily,
                          fontSize: 12,
                          color: AppColors.heroDate,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  if (showBack) const BackButton(color: AppColors.white),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.tr(title),
                          style: const TextStyle(
                            fontFamily: AppTypography.fontFamily,
                            fontSize: 32,
                            fontWeight: FontWeight.w700,
                            height: 1.15,
                            color: AppColors.white,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          context.tr(subtitle),
                          style: const TextStyle(
                            fontFamily: AppTypography.fontFamily,
                            fontSize: 14,
                            color: AppColors.heroSubtitle,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (showHelp) const _HelpAction(),
                  if (showNotifications) const _NotificationsAction(),
                ],
              ),
              if (trailing != null) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                trailing!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _HelpAction extends StatelessWidget {
  const _HelpAction();

  @override
  Widget build(BuildContext context) {
    return IconButton(
      color: AppColors.white,
      icon: const Icon(Icons.chat_bubble_outline),
      tooltip: context.tr('Help'),
      onPressed: () => showDemoHelper(context),
    );
  }
}

class _NotificationsAction extends StatelessWidget {
  const _NotificationsAction();

  @override
  Widget build(BuildContext context) {
    return IconButton(
      color: AppColors.white,
      icon: const Icon(Icons.notifications_none),
      tooltip: context.tr('Notifications'),
      onPressed: () => Navigator.of(context).pushNamed(AppRoutes.notifications),
    );
  }
}

/// KPI tile from Figma: label (metadata), value (36/700), caption (cyan).
class FigmaKpi extends StatelessWidget {
  const FigmaKpi({
    super.key,
    required this.label,
    required this.value,
    required this.caption,
  });

  final String label;
  final String value;
  final String caption;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              label,
              style: const TextStyle(
                fontFamily: AppTypography.fontFamily,
                fontSize: 14,
                color: AppColors.slate,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              value,
              style: const TextStyle(
                fontFamily: AppTypography.fontFamily,
                fontSize: 32,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              caption,
              style: const TextStyle(
                fontFamily: AppTypography.fontFamily,
                fontSize: 12,
                color: AppColors.cyan,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Date/time/tag line used on Figma screens (e.g. `04 NOV 2026`).
String get figmaDemoDate => AppConstants.sharedOrderDate.toUpperCase();
