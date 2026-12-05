import 'package:flutter/material.dart';

import '../../l10n/app_strings.dart';

/// Reusable 48 px action button. Primary (default) / secondary. Disabled when
/// [onPressed] is null. Optional loading. (2.4)
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.loading = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool loading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final child = loading
        ? const SizedBox(
            height: 18,
            width: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 18),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(context.tr(label), textAlign: TextAlign.center),
              ),
            ],
          );

    const style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll<Size>(Size(48, 48)),
    );

    return switch (variant) {
      AppButtonVariant.primary => ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: style,
        child: child,
      ),
      AppButtonVariant.secondary => OutlinedButton(
        onPressed: loading ? null : onPressed,
        style: style,
        child: child,
      ),
    };
  }
}

enum AppButtonVariant { primary, secondary }
