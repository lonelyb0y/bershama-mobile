import 'package:flutter/material.dart';

import '../../l10n/app_strings.dart';

/// Visual feedback helper (2.5): SnackBar instead of calling an API.
void showAppSnackBar(
  BuildContext context,
  String message, {
  SnackBarAction? action,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(context.tr(message)), action: action),
    );
}
