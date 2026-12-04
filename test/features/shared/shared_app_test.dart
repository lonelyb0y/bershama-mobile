import 'package:bershama_mobile/app.dart';
import 'package:bershama_mobile/core/routes/app_routes.dart';
import 'package:bershama_mobile/data/repositories/order_repository.dart';
import 'package:bershama_mobile/state/session_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await (FontLoader('Inter')
          ..addFont(rootBundle.load('assets/fonts/Inter-Regular.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Inter-Medium.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Inter-SemiBold.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Inter-Bold.ttf')))
        .load();
  });

  testWidgets('startup replaces splash without a hidden root route', (
    tester,
  ) async {
    await tester.pumpWidget(const BershamaApp());
    await tester.pumpAndSettle();
    final orders = tester
        .element(find.text('Continue'))
        .read<OrderRepository>();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    final signIn = tester.element(find.text('Welcome to BERSHAMA'));
    expect(ModalRoute.of(signIn)?.settings.name, AppRoutes.signIn);
    expect(Navigator.of(signIn).canPop(), isFalse);
    expect(signIn.read<OrderRepository>(), same(orders));
  });

  testWidgets('driver dashboard links to account and notifications', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const BershamaApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    final signInButton = find.text('Sign in securely');
    await tester.ensureVisible(signInButton);
    await tester.tap(signInButton);
    await tester.pumpAndSettle();
    final role = find.text('Delivery Driver');
    await tester.scrollUntilVisible(role, 100);
    await tester.tap(role);
    await tester.pumpAndSettle();

    final accountTab = find.text('Account');
    final dashboard = Navigator.of(tester.element(accountTab));
    expect(
      ModalRoute.of(tester.element(accountTab))?.settings.name,
      AppRoutes.driverDashboard,
    );
    await tester.tap(accountTab);
    await tester.pumpAndSettle();
    expect(find.text('Account & security'), findsOneWidget);
    expect(find.text('Ahmed Hassan'), findsOneWidget);
    expect(find.text('Delivery Driver · CAI-214 · Cairo East'), findsOneWidget);
    expect(find.text('ahmed.hassan@cargo.example'), findsOneWidget);
    expect(find.text('mariam.adel@alshifa.example'), findsNothing);
    expect(tester.takeException(), isNull);
    final darkTheme = find.byType(SwitchListTile);
    await tester.scrollUntilVisible(darkTheme, 150);
    await tester.tap(darkTheme);
    await tester.pumpAndSettle();
    expect(
      tester.element(darkTheme).read<SessionNotifier>().themeMode,
      ThemeMode.dark,
    );
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(accountTab, findsOneWidget);

    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();
    expect(find.text('Notifications'), findsOneWidget);
    expect(tester.takeException(), isNull);
    dashboard.pop();
    await tester.pumpAndSettle();
    expect(accountTab, findsOneWidget);

    await tester.tap(accountTab);
    await tester.pumpAndSettle();
    final signOut = find.text('Sign out');
    await tester.scrollUntilVisible(signOut, 150);
    await tester.pumpAndSettle();
    expect(signOut.hitTestable(), findsOneWidget);
    await tester.tap(signOut);
    await tester.pumpAndSettle();
    final signIn = tester.element(find.text('Welcome to BERSHAMA'));
    expect(Navigator.of(signIn).canPop(), isFalse);
    expect(signIn.read<SessionNotifier>().user, isNull);
  });

  testWidgets('account hero and back stay usable on a compact viewport', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 480);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const BershamaApp());
    await tester.pumpAndSettle();
    final splash = tester.element(find.text('Continue'));
    Navigator.of(splash).pushNamed(AppRoutes.account);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Account & security').hitTestable(), findsOneWidget);
    expect(find.text('Dr. Mariam Adel').hitTestable(), findsOneWidget);
    expect(find.byTooltip('Notifications').hitTestable(), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Continue'), findsOneWidget);
  });

  test('nested Figma exports load from the app bundle', () async {
    for (final path in [
      'assets/images/figma-export/start-screen.png',
      'assets/images/figma-export/medicine-catalog-0.jpg',
    ]) {
      expect((await rootBundle.load(path)).lengthInBytes, greaterThan(0));
    }
  });

  test('route arguments round-trip IDs and reject malformed input', () {
    expect(
      AppRoutes.readId(AppRoutes.medicineArgs('PND-500-24'), 'medicineId'),
      'PND-500-24',
    );
    const id = '#BS-261104-0842';
    expect(AppRoutes.readId(AppRoutes.orderArgs(id), 'orderId'), id);
    expect(AppRoutes.readId({'orderId': ' $id '}, 'orderId'), id);
    for (final args in [
      null,
      id,
      <String, Object?>{},
      {'orderId': 42},
      {'orderId': ' \t '},
    ]) {
      expect(AppRoutes.readId(args, 'orderId'), isNull);
    }
  });
}
