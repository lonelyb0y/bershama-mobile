import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_strings.dart';
import '../../state/session_notifier.dart';

class AppLanguageMenu extends StatelessWidget {
  const AppLanguageMenu({super.key, this.onDark = false});

  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final code = Localizations.localeOf(context).languageCode;
    return PopupMenuButton<String>(
      tooltip: context.tr('Language'),
      initialValue: code,
      icon: Icon(Icons.language, color: onDark ? Colors.white : null),
      onSelected: (value) =>
          context.read<SessionNotifier>().setLocale(Locale(value)),
      itemBuilder: (context) => const [
        PopupMenuItem(value: 'en', child: Text('English')),
        PopupMenuItem(value: 'ar', child: Text('العربية')),
      ],
    );
  }
}
