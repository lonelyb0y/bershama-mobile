import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/routes/app_router.dart';
import 'core/routes/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'state/cart_notifier.dart';
import 'state/session_notifier.dart';

/// Root app. Named routing + light/dark; providers; mock data layer.
class BershamaApp extends StatelessWidget {
  const BershamaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<SessionNotifier>(
          create: (_) => SessionNotifier(),
        ),
        ChangeNotifierProvider<CartNotifier>(
          create: (_) {
            final cart = CartNotifier()..seedDemo();
            return cart;
          },
        ),
      ],
      child: Consumer<SessionNotifier>(
        builder: (context, session, _) {
          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: session.themeMode,
            initialRoute: AppRoutes.splash,
            onGenerateRoute: AppRouter.onGenerateRoute,
          );
        },
      ),
    );
  }
}
