import 'package:flutter/material.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_button.dart';

/// 01 Branded splash. Image from `00 Start Screen.svg` (Figma export).
/// `Continue` → 02.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Image.asset(
            'assets/images/figma-export/start-screen.png',
            fit: BoxFit.cover, // real Figma start-screen art
            errorBuilder: (context, error, stack) =>
                const ColoredBox(color: Color(0xFF071329)),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.screenInset),
                child: AppButton(
                  label: 'Continue',
                  onPressed: () =>
                      Navigator.of(context)
                          .pushReplacementNamed(AppRoutes.signIn),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
