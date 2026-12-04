import 'package:bershama_mobile/app.dart';
import 'package:bershama_mobile/core/constants/app_constants.dart';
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
    await tester.tap(find.byTooltip('Back'));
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

  for (final (title, route, userName) in [
    ('Pharmacy Manager', AppRoutes.pharmacyDashboard, 'Dr. Mariam Adel'),
    (
      'Warehouse or Hub Administrator',
      AppRoutes.warehouseDashboard,
      'Omar Mostafa',
    ),
    ('Logistics Dispatcher', AppRoutes.dispatcherFleet, 'Salma Nabil'),
  ]) {
    testWidgets('$title dashboard links to account and notifications', (
      tester,
    ) async {
      _setViewport(tester, const Size(390, 844));
      await tester.pumpWidget(const BershamaApp());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      final signIn = find.text('Sign in securely');
      await tester.ensureVisible(signIn);
      await tester.tap(signIn);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text(title), 100);
      await tester.pumpAndSettle();
      await tester.tap(find.text(title));
      await tester.pumpAndSettle();

      final accountTab = find.text('Account');
      expect(ModalRoute.of(tester.element(accountTab))?.settings.name, route);
      await tester.tap(accountTab);
      await tester.pumpAndSettle();
      expect(find.text('Account & security'), findsOneWidget);
      expect(find.text(userName), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(accountTab, findsOneWidget);

      await tester.tap(find.byTooltip('Notifications'));
      await tester.pumpAndSettle();
      expect(find.text('Notifications'), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(accountTab, findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'notifications follow a live edited order, not the seed timeline',
    (tester) async {
      _setViewport(tester, const Size(390, 844));
      await tester.pumpWidget(const BershamaApp());
      await tester.pumpAndSettle();
      final splash = tester.element(find.text('Continue'));
      final repo = splash.read<OrderRepository>();
      Navigator.of(splash).pushNamed(AppRoutes.notifications);
      await tester.pumpAndSettle();

      const id = AppConstants.sharedOrderId;
      const editedPacks = {'PND-500-24': 2, 'GLU-500-50': 1};
      final confirmed = find.text('Order confirmed');
      final packed = find.text('Order packed and verified');
      final shipped = find.text('Your order is on its way');
      final seedCod = find.text('$id · EGP 4,050.00 · Cash on delivery');
      final editedCod = find.text('$id · EGP 204.00 · Cash on delivery');
      expect(confirmed, findsOneWidget);
      expect(seedCod, findsOneWidget);
      expect(packed, findsNothing);
      expect(shipped, findsNothing);
      expect(find.text('Batch nearing expiry'), findsOneWidget);
      expect(find.text('Receiving complete'), findsOneWidget);

      expect(
        repo.placeDemoOrder(editedPacks, deliverySlot: 'Today'),
        isNotNull,
      );
      await tester.pumpAndSettle();
      expect(seedCod, findsNothing);
      expect(editedCod, findsOneWidget);
      expect(packed, findsNothing);

      expect(
        repo.completePacking(
          id,
          verifiedPacks: editedPacks,
          sealsVerified: true,
        ),
        isTrue,
      );
      await tester.pumpAndSettle();
      expect(packed, findsOneWidget);
      expect(find.text('#0842 · 3 packs in 1 carton'), findsOneWidget);
      expect(shipped, findsNothing);

      expect(repo.enqueue(id), isTrue);
      expect(
        repo.assign(
          id,
          driverId: 'Ahmed Hassan',
          vehicleId: 'CAI-214',
          routeId: 'CE-04',
        ),
        isTrue,
      );
      expect(repo.releaseRoute(id), isTrue);
      await tester.pumpAndSettle();
      expect(shipped, findsOneWidget);

      expect(
        repo.confirmDelivery(
          id,
          recipient: 'Demo recipient',
          sealsVerified: true,
          signatureConfirmed: true,
          cashCollectedEgp: 204,
        ),
        isTrue,
      );
      await tester.pumpAndSettle();
      expect(find.text('Order delivered'), findsOneWidget);
    },
  );

  testWidgets('notifications filters and visible back fit at 320 px', (
    tester,
  ) async {
    _setViewport(tester, const Size(320, 480));
    await tester.pumpWidget(const BershamaApp());
    await tester.pumpAndSettle();
    final splash = tester.element(find.text('Continue'));
    Navigator.of(splash).pushNamed(AppRoutes.notifications);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('System').hitTestable(), findsOneWidget);
    await tester.tap(find.text('Stock'));
    await tester.pumpAndSettle();
    expect(find.text('Batch nearing expiry').hitTestable(), findsOneWidget);
    expect(find.text('Order confirmed'), findsNothing);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Continue'), findsOneWidget);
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

void _setViewport(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}
