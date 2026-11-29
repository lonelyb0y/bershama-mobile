import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';
import 'app_app_bar.dart';
import 'app_bottom_nav.dart';

/// Shared role shell: AppAppBar (+bell) + 68 px 4-slot bottom nav.
/// [body] = current screen; [items] = role-specific destinations.
class RoleShell extends StatelessWidget {
  const RoleShell({
    super.key,
    required this.title,
    required this.body,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final String title;
  final Widget body;
  final List<AppNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppAppBar(title: title),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.screenInset),
        child: body,
      ),
      bottomNavigationBar: AppBottomNav(
        items: items,
        currentIndex: currentIndex,
        onTap: onTap,
      ),
    );
  }
}
