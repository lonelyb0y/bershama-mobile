import 'dart:math' as math;

import 'package:bershama_mobile/core/routes/app_routes.dart';
import 'package:bershama_mobile/core/theme/app_colors.dart';
import 'package:bershama_mobile/state/session_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../integration/app_test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadBundledFonts);

  testWidgets('dark common screens keep key copy and actions readable', (
    tester,
  ) async {
    await mountApp(tester, const Size(390, 844));
    final splash = tester.element(find.text('Continue'));
    final navigator = Navigator.of(splash);
    splash.read<SessionNotifier>().toggleDark(true);
    await tester.tap(find.text('Continue'));
    await settle(tester, 'dark sign in');
    for (final copy in [
      'Remember me',
      'Forgot password?',
      'Explore the demo workspace',
      'Populated training account. No real business or patient data.',
      'Continue as demo',
    ]) {
      _expectContrast(tester, find.text(copy), AppColors.darkBlue);
    }

    await tester.tap(find.text('Continue as demo'));
    await settle(tester, 'dark role selection');
    _expectContrast(
      tester,
      find.textContaining('Demo access includes all four roles'),
      AppColors.darkBlue,
    );
    _expectContrast(
      tester,
      find.text('Permissions follow your role'),
      AppColors.darkBlue,
    );
    _expectContrast(tester, find.textContaining('Mariam Adel'), AppColors.navy);

    navigator.pushNamed(AppRoutes.notifications);
    await settle(tester, 'dark notifications');
    _expectContrast(tester, find.text('Today'), AppColors.darkBlue);
    _expectContrast(tester, find.text('Mark all as read'), AppColors.darkBlue);
    _expectContrast(
      tester,
      find.textContaining('· Order update').first,
      AppColors.navy,
    );
  });
}

void _expectContrast(WidgetTester tester, Finder finder, Color background) {
  expect(finder.hitTestable(), findsOneWidget);
  final widget = tester.widget<Text>(finder);
  final foreground =
      widget.style?.color ??
      DefaultTextStyle.of(tester.element(finder)).style.color!;
  final a = foreground.computeLuminance();
  final b = background.computeLuminance();
  expect(
    (math.max(a, b) + .05) / (math.min(a, b) + .05),
    greaterThanOrEqualTo(4.5),
    reason: widget.data,
  );
}
