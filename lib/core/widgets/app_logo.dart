import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../theme/app_colors.dart';

/// Bershama logo. Uses the real logo exported from the Figma SVG
/// (`00 Start Screen` / `01 Common · 02 Sign in`), proportional crop only,
/// never redrawn. Fallback text if asset is missing.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.height = 32});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/bershama_logo.png',
      height: height,
      fit: BoxFit.contain, // proportional crop; never stretch
      errorBuilder: (context, error, stack) => Text(
        AppConstants.appName.toUpperCase(),
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: AppColors.primaryBlue,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}
