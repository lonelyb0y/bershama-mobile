import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../theme/app_colors.dart';

/// Bershama logo. Original pixels · proportional crop · do not redraw.
/// Falls back to a text wordmark until the asset is dropped in.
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
