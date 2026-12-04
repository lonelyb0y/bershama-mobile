import 'package:bershama_mobile/core/constants/app_constants.dart';
import 'package:bershama_mobile/core/routes/app_router.dart';
import 'package:bershama_mobile/core/routes/app_routes.dart';
import 'package:bershama_mobile/core/theme/app_theme.dart';
import 'package:bershama_mobile/data/repositories/order_repository.dart';
import 'package:bershama_mobile/models/order_status.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

const _id = AppConstants.sharedOrderId;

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

  testWidgets('queue waits for warehouse enqueue before offering assignment', (
    tester,
  ) async {
    final repository = OrderRepository();
    await _mount(tester, repository, route: AppRoutes.assignmentQueue);

    expect(find.text('Pending deliveries'), findsOneWidget);
    expect(find.text('SH-1104-27'), findsOneWidget);
    expect(find.text('Waiting for warehouse'), findsOneWidget);
    expect(find.text('Assign shipment'), findsNothing);

    _pack(repository);
    await tester.pumpAndSettle();
    expect(find.text('Assign shipment'), findsNothing);
    expect(repository.enqueue(_id), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('Assign shipment'), findsOneWidget);
  });

  testWidgets('queue filters shipment and destination, and uses real tabs', (
    tester,
  ) async {
    final repository = OrderRepository();
    _pack(repository);
    expect(repository.enqueue(_id), isTrue);
    await _mount(tester, repository, route: AppRoutes.assignmentQueue);

    final search = find.byType(TextField);
    for (final query in [' sh-1104-27 ', 'nasr city', 'al shifa']) {
      await tester.enterText(search, query);
      await tester.pumpAndSettle();
      expect(find.text('SH-1104-27'), findsOneWidget);
    }
    await tester.enterText(search, 'unrelated destination');
    await tester.pumpAndSettle();
    expect(find.text('SH-1104-27'), findsNothing);
    await tester.enterText(search, '');
    await tester.pumpAndSettle();

    await _tap(tester, find.text('Assigned'));
    expect(find.text('SH-1104-27'), findsNothing);
    await _tap(tester, find.text('Priority'));
    expect(find.text('Assign shipment'), findsOneWidget);
    await _tap(tester, find.text('Unassigned'));
    expect(find.text('Assign shipment'), findsOneWidget);
  });

  testWidgets('compact fleet flow assigns once, releases once and monitors', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 480);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final repository = OrderRepository();
    _pack(repository);
    expect(repository.enqueue(_id), isTrue);
    var mutations = 0;
    repository.addListener(() => mutations++);
    await _mount(tester, repository);
    await tester.scrollUntilVisible(find.text('Routes'), 150);
    await _tap(tester, find.text('Routes'));
    expect(find.text('Cairo East route'), findsOneWidget);
    expect(find.text('Release route to driver'), findsNothing);
    await _tap(tester, find.byTooltip('Back'));
    await _tap(tester, find.text('Queue'));
    final assign = find.text('Assign shipment');
    await _scrollQueueTo(tester, assign);
    await _tap(tester, assign);
    expect(find.text('SH-1104-27 · Order #0842'), findsOneWidget);
    expect(repository.assignment, isNull);

    final confirm = find.text('Confirm assignment to CE-04');
    await tester.tap(confirm);
    await tester.tap(confirm, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(repository.assignment, (
      driverId: 'Ahmed Hassan',
      vehicleId: 'CAI-214',
      routeId: 'CE-04',
    ));
    expect(repository.byId(_id)!.lifecycle, OrderLifecycle.prepared);
    expect(mutations, 1);
    expect(find.text('Cairo East route'), findsOneWidget);

    final release = find.text('Release route to driver');
    await tester.tap(release);
    await tester.tap(release, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(repository.byId(_id)!.lifecycle, OrderLifecycle.dispatched);
    expect(mutations, 2);
    expect(find.text('Shipment monitoring'), findsOneWidget);
    expect(find.text('In transit'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Demo telemetry · No live vehicle or sensor connection'),
      150,
    );
    await _tap(tester, find.byTooltip('Back'));
    expect(find.text('Pending deliveries'), findsOneWidget);
    expect(find.text('Assign shipment'), findsNothing);
    await tester.ensureVisible(find.text('Assigned'));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Assigned'));
    final monitor = find.text('Monitor shipment');
    await _scrollQueueTo(tester, monitor);
    expect(monitor.hitTestable(), findsOneWidget);
    await _tap(tester, find.byTooltip('Back'));
    await _tap(tester, find.text('Monitoring'));
    expect(find.text('In transit'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('alternate vehicle persists and monitoring reacts to proof', (
    tester,
  ) async {
    final repository = OrderRepository();
    _pack(repository);
    expect(repository.enqueue(_id), isTrue);
    await _mount(tester, repository);
    await _tap(tester, find.text('Monitoring'));
    expect(find.text('Awaiting route release'), findsOneWidget);
    expect(find.text('In transit'), findsNothing);
    await _tap(tester, find.byTooltip('Back'));

    await _open(tester, AppRoutes.shipmentAssignment, AppRoutes.orderArgs(_id));
    final alternate = find.text('CAI-306');
    await tester.scrollUntilVisible(alternate, 150);
    await _tap(tester, alternate);
    await _tap(tester, find.text('Confirm assignment to CE-04'));
    expect(repository.assignment?.vehicleId, 'CAI-306');
    expect(find.text('CE-04 · CAI-306 · Ahmed Hassan'), findsOneWidget);
    await _tap(tester, find.text('Release route to driver'));
    expect(find.text('In transit'), findsOneWidget);
    expect(
      repository.confirmDelivery(
        _id,
        recipient: 'Dr. Mariam Adel',
        sealsVerified: true,
        signatureConfirmed: true,
        cashCollectedEgp: 4050,
      ),
      isTrue,
    );
    await tester.pumpAndSettle();
    expect(find.text('In transit'), findsNothing);
    expect(find.text('Delivered'), findsOneWidget);
    expect(find.text('Dr. Mariam Adel'), findsOneWidget);
  });

  for (final route in [
    AppRoutes.shipmentAssignment,
    AppRoutes.routePlan,
    AppRoutes.shipmentMonitoring,
  ]) {
    testWidgets('$route rejects missing, malformed and unknown IDs', (
      tester,
    ) async {
      final repository = OrderRepository();
      await _mount(tester, repository);
      for (final args in [
        null,
        {'orderId': 42},
        AppRoutes.orderArgs('#unknown'),
      ]) {
        await _open(tester, route, args);
        expect(find.text('Shipment not found'), findsOneWidget);
        expect(find.text('Release route to driver'), findsNothing);
        expect(find.text('Confirm assignment to CE-04'), findsNothing);
        await _tap(tester, find.byTooltip('Back'));
        expect(find.text('Cairo fleet control'), findsOneWidget);
      }
      expect(repository.assignment, isNull);
    });
  }
}

void _pack(OrderRepository repository) {
  expect(
    repository.completePacking(
      _id,
      verifiedPacks: repository.linePacks,
      sealsVerified: true,
    ),
    isTrue,
  );
}

Future<void> _mount(
  WidgetTester tester,
  OrderRepository repository, {
  String route = AppRoutes.dispatcherFleet,
}) async {
  addTearDown(repository.dispose);
  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: repository,
      child: MaterialApp(
        theme: AppTheme.light(),
        initialRoute: route,
        onGenerateInitialRoutes: (name) => [
          AppRouter.onGenerateRoute(RouteSettings(name: name)),
        ],
        onGenerateRoute: AppRouter.onGenerateRoute,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _open(WidgetTester tester, String route, Object? args) async {
  final context = tester.element(find.text('Cairo fleet control'));
  Navigator.of(context).pushNamed(route, arguments: args);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  expect(finder.hitTestable(), findsOneWidget);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _scrollQueueTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    100,
    scrollable: find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
}
