import 'package:flutter/material.dart';

import '../../core/routes/app_routes.dart';

/// Reusable app bar. Notification **bell → /notifications** from any role.
class AppAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AppAppBar({
    super.key,
    required this.title,
    this.actions,
    this.showBell = true,
  });

  final String title;
  final List<Widget>? actions;
  final bool showBell;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      actions: <Widget>[
        ...?actions,
        if (showBell)
          IconButton(
            icon: const Icon(Icons.notifications_none),
            tooltip: 'Notifications',
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.notifications),
          ),
      ],
    );
  }
}
