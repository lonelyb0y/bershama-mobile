import 'package:bershama_mobile/core/constants/app_constants.dart';
import 'package:bershama_mobile/core/routes/app_router.dart';
import 'package:bershama_mobile/core/routes/app_routes.dart';
import 'package:bershama_mobile/core/theme/app_theme.dart';
import 'package:bershama_mobile/data/repositories/order_repository.dart';
import 'package:bershama_mobile/models/order_status.dart';
import 'package:bershama_mobile/state/session_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

const _id = AppConstants.sharedOrderId;
final _args = AppRoutes.orderArgs(_id);
const _confirmation = 'Confirm delivery & cash collection';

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

  testWidgets('compact dashboard and route wait for dispatcher release', (
    tester,
  ) async {
    final repository = OrderRepository();
    final nav = await _mount(tester, repository, size: const Size(320, 480));
    expect(find.text('Awaiting route release'), findsWidgets);
    expect(find.text('Next stop: Al Shifa'), findsNothing);
    expect(find.text('Open current stop'), findsNothing);
    expect(tester.takeException(), isNull);
    await _tap(tester, 'View route');
    expect(find.text('Your route & stops'), findsOneWidget);
    expect(nav.currentState!.canPop(), isTrue);
    expect(find.text('Awaiting route release'), findsWidgets);

    _assign(repository);
    await tester.pumpAndSettle();
    expect(find.text('Awaiting route release'), findsWidgets);
    for (final route in [
      AppRoutes.currentStop,
      AppRoutes.deliveryDetails,
      AppRoutes.proofOfDelivery,
    ]) {
      await _open(tester, nav, route, _args);
      expect(find.text('Awaiting route release'), findsWidgets);
      expect(find.text(_confirmation), findsNothing);
      await _back(tester);
    }
    expect(repository.proof, isNull);
    expect(repository.releaseRoute(_id), isTrue);
    await tester.pumpAndSettle();
    await _tap(tester, 'Open current stop');
    expect(find.text('Next: Al Shifa Pharmacy'), findsOneWidget);
    await _back(tester);
    await _back(tester);
    expect(
      find.text('Cairo East · CAI-306 · Shift ends 17:00'),
      findsOneWidget,
    );
    await _reveal(tester, find.text('Order / shipment'));
    expect(find.text('#0842 / SH-1104-27'), findsOneWidget);
    await _tap(tester, 'Open current stop');
    expect(find.text('Next: Al Shifa Pharmacy'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('compact route loop records exact live COD once and updates 13', (
    tester,
  ) async {
    final repository = OrderRepository();
    expect(
      repository.placeDemoOrder({
        'PND-500-24': 2,
        'GLU-500-50': 1,
      }, deliverySlot: 'Today · 14:00–16:00'),
      isNotNull,
    );
    _assign(repository);
    expect(repository.releaseRoute(_id), isTrue);
    var updates = 0;
    repository.addListener(() => updates++);
    final nav = await _mount(tester, repository, size: const Size(320, 480));
    await _open(tester, nav, AppRoutes.orderTracking, _args);
    expect(find.text('Your delivery is close'), findsOneWidget);
    await _back(tester);

    await _tap(tester, 'Route');
    await _tap(tester, 'Open current stop');
    await _tap(tester, 'I’ve arrived · View delivery');
    expect(find.text('Delivery details'), findsOneWidget);
    await _reveal(tester, find.text('EGP 204.00'));
    expect(find.text('EGP 4,050.00'), findsNothing);
    await _tap(tester, 'Collect proof of delivery');
    expect(find.text('Proof of delivery'), findsOneWidget);

    await _reject(tester, repository);
    await _enter(tester, 'Recipient name', ' Demo Recipient ');
    await _enter(tester, 'Cash collected (EGP)', '4050');
    await _reject(tester, repository);
    await _enter(tester, 'Cash collected (EGP)', '204.00');
    await _tap(tester, 'Cash payment collected');
    await _tap(tester, '1 of 1 cartons received');
    await _reject(tester, repository); // Signature missing.
    await _tap(tester, 'Use sample signature');
    await _tap(tester, 'Clear');
    await _reject(tester, repository);
    await _tap(tester, 'Use sample signature');
    await _tap(tester, '1 of 1 cartons received');
    await _reject(tester, repository); // Seals not confirmed.
    await _tap(tester, '1 of 1 cartons received');
    await _tap(tester, 'Cash payment collected');
    await _reject(tester, repository); // Cash collection not confirmed.
    await _tap(tester, 'Cash payment collected');
    await _enter(tester, 'Recipient name', '   ');
    await _reject(tester, repository);
    await _enter(tester, 'Recipient name', ' Demo Recipient ');
    await _enter(tester, 'Cash collected (EGP)', '4050');
    await _reject(tester, repository); // All checks set, but seed COD is wrong.
    await _enter(tester, 'Cash collected (EGP)', '204.00');
    final confirm = find.text(_confirmation);
    await tester.tap(confirm);
    await tester.tap(confirm, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('Delivery completed'), findsOneWidget);
    expect(find.text('Receipt POD-261104-0842'), findsOneWidget);
    await _reveal(tester, find.text('Demo Recipient'));
    expect(find.text('Demo Recipient'), findsOneWidget);
    expect(repository.proof, (
      recipient: 'Demo Recipient',
      cashCollectedEgp: 204,
    ));
    expect(repository.byId(_id)!.lifecycle, OrderLifecycle.delivered);
    expect(updates, 1);

    await _tap(tester, 'Continue to next stop');
    expect(find.text('Your route & stops'), findsOneWidget);
    expect(find.text('Open current stop'), findsNothing);
    await _back(tester);
    expect(find.text('Let’s deliver, Ahmed'), findsOneWidget);
    expect(nav.currentState!.canPop(), isFalse);
    await _tap(tester, 'History');
    expect(find.text('Delivery completed'), findsOneWidget);
    await _tap(tester, 'Continue to next stop');
    await _back(tester);
    expect(nav.currentState!.canPop(), isFalse);
    await _open(tester, nav, AppRoutes.proofOfDelivery, _args);
    expect(find.text(_confirmation), findsNothing);
    await _back(tester);

    await _open(tester, nav, AppRoutes.orderTracking, _args);
    expect(find.text('Delivery completed'), findsOneWidget);
    expect(find.textContaining('Delivered'), findsWidgets);
    expect(find.text('$_id · SH-1104-27'), findsOneWidget);
    await _reveal(tester, find.text('Cash collected'));
    expect(find.text('EGP 204.00'), findsWidgets);
    expect(updates, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dashboard goes straight to stop, and opens shared chrome', (
    tester,
  ) async {
    final repository = OrderRepository();
    _assign(repository);
    expect(repository.releaseRoute(_id), isTrue);
    await _mount(tester, repository);
    await _tap(tester, 'Open current stop');
    await _tap(tester, 'I’ve arrived · View delivery');
    await _tap(tester, 'Collect proof of delivery');
    await _back(tester);
    await _back(tester);
    await _back(tester);
    await _tap(tester, 'History');
    expect(find.text('No delivery receipt yet'), findsOneWidget);
    await _back(tester);
    await _tap(tester, 'Account');
    expect(find.text('Account & security'), findsOneWidget);
    await _back(tester);
    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();
    expect(find.text('Notifications'), findsWidgets);
    await _back(tester);
    expect(find.text('Let’s deliver, Ahmed'), findsOneWidget);
  });

  testWidgets('stop overflow reports a problem once, not a delivery', (
    tester,
  ) async {
    final repository = OrderRepository();
    _assign(repository);
    expect(repository.releaseRoute(_id), isTrue);
    var updates = 0;
    repository.addListener(() => updates++);
    final nav = await _mount(tester, repository);
    await _tap(tester, 'Open current stop');
    await tester.tap(find.byTooltip('Delivery options'));
    await tester.pumpAndSettle();
    await _tap(tester, 'Report a problem');
    await _tap(tester, 'Submit report');
    expect(repository.problemReason, isNull);
    await tester.enterText(find.byType(TextField), ' Recipient unavailable ');
    await tester.pumpAndSettle();
    await _tap(tester, 'Submit report');
    expect(repository.problemReason, 'Recipient unavailable');
    expect(repository.proof, isNull);
    expect(updates, 1);
    expect(find.text('Problem Reported'), findsWidgets);
    expect(find.text('I’ve arrived · View delivery'), findsNothing);
    await _back(tester);
    await _open(tester, nav, AppRoutes.orderTracking, _args);
    expect(find.text('Delivery problem'), findsOneWidget);
  });

  for (final route in [
    AppRoutes.currentStop,
    AppRoutes.deliveryDetails,
    AppRoutes.proofOfDelivery,
    AppRoutes.completedReceipt,
  ]) {
    testWidgets('$route rejects bad IDs, preserving Back', (tester) async {
      final repository = OrderRepository();
      final nav = await _mount(tester, repository);
      for (final args in [
        null,
        _id,
        {AppRoutes.argOrderId: 42},
        AppRoutes.orderArgs(' '),
        AppRoutes.orderArgs('#0842'),
        AppRoutes.orderArgs('#unknown'),
        AppRoutes.orderArgs('#BS-261104-0843'),
      ]) {
        await _open(tester, nav, route, args);
        expect(find.text('Delivery not found'), findsOneWidget);
        await _back(tester);
        expect(find.text('Let’s deliver, Ahmed'), findsOneWidget);
      }
      expect(repository.proof, isNull);
    });
  }
}

void _assign(OrderRepository repository) {
  expect(
    repository.completePacking(
      _id,
      verifiedPacks: repository.linePacks,
      sealsVerified: true,
    ),
    isTrue,
  );
  expect(repository.enqueue(_id), isTrue);
  expect(
    repository.assign(
      _id,
      driverId: 'Ahmed Hassan',
      vehicleId: 'CAI-306',
      routeId: 'CE-04',
    ),
    isTrue,
  );
}

Future<GlobalKey<NavigatorState>> _mount(
  WidgetTester tester,
  OrderRepository repository, {
  Size size = const Size(390, 844),
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(repository.dispose);
  final nav = GlobalKey<NavigatorState>();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: repository),
        ChangeNotifierProvider(create: (_) => SessionNotifier()),
      ],
      child: MaterialApp(
        navigatorKey: nav,
        theme: AppTheme.light(),
        initialRoute: AppRoutes.driverDashboard,
        onGenerateInitialRoutes: (name) => [
          AppRouter.onGenerateRoute(RouteSettings(name: name)),
        ],
        onGenerateRoute: AppRouter.onGenerateRoute,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return nav;
}

Future<void> _open(
  WidgetTester tester,
  GlobalKey<NavigatorState> nav,
  String route,
  Object? args,
) async {
  nav.currentState!.pushNamed(route, arguments: args);
  await tester.pumpAndSettle();
}

Future<void> _reveal(WidgetTester tester, Finder finder) async {
  if (finder.hitTestable().evaluate().isNotEmpty) return;
  final scrollables = find.byType(Scrollable);
  expect(scrollables, findsWidgets, reason: 'Cannot scroll to $finder');
  final scrollable = scrollables.first;
  await tester.drag(scrollable, const Offset(0, 1000));
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(finder, 100, scrollable: scrollable);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String label) async {
  final finder = find.text(label);
  await _reveal(tester, finder);
  expect(finder.hitTestable(), findsOneWidget);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _back(WidgetTester tester) async {
  final back = find.byTooltip('Back');
  expect(back.hitTestable(), findsOneWidget);
  await tester.tap(back);
  await tester.pumpAndSettle();
}

Future<void> _enter(WidgetTester tester, String label, String value) async {
  final field = find.widgetWithText(TextField, label);
  await _reveal(tester, field);
  await tester.enterText(field, value);
  await tester.pumpAndSettle();
}

Future<void> _reject(WidgetTester tester, OrderRepository repository) async {
  await _tap(tester, _confirmation);
  expect(find.text('Incomplete proof'), findsOneWidget);
  await _tap(tester, 'OK');
  expect(repository.proof, isNull);
  expect(repository.byId(_id)!.lifecycle, OrderLifecycle.dispatched);
}
