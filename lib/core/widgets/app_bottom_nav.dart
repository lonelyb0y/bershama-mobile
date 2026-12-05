import 'package:flutter/material.dart';

import '../../l10n/app_strings.dart';
import '../theme/app_spacing.dart';

/// 68 px 4-slot bottom nav, icon + label. `setState`/parent owns index.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<AppNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      height: AppSpacing.navHeight,
      selectedIndex: currentIndex.clamp(0, items.length - 1),
      onDestinationSelected: onTap,
      labelBehavior: MediaQuery.textScalerOf(context).scale(16) > 24
          ? NavigationDestinationLabelBehavior.alwaysHide
          : null,
      destinations: items
          .map(
            (i) => NavigationDestination(
              icon: Icon(i.icon),
              label: context.tr(i.label),
              tooltip: context.tr(i.label),
            ),
          )
          .toList(growable: false),
    );
  }
}

class AppNavItem {
  const AppNavItem({required this.icon, required this.label});
  final IconData icon;
  final String label;
}
