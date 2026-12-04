import 'package:bershama_mobile/app.dart';
import 'package:bershama_mobile/core/constants/app_constants.dart';
import 'package:bershama_mobile/core/routes/app_routes.dart';
import 'package:bershama_mobile/data/repositories/order_repository.dart';
import 'package:bershama_mobile/models/order_status.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader('Inter')
          ..addFont(rootBundle.load('assets/fonts/Inter-Regular.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Inter-SemiBold.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Inter-Bold.ttf')))
        .load();
  });

  for (final size in [const Size(390, 844), const Size(320, 480)]) {
    testWidgets(
      'warehouse receives separately and hands off verified picks at $size',
      (tester) async {
        final (nav, repo) = await start(tester, size);
        const id = AppConstants.sharedOrderId;
        nav.pushNamed(AppRoutes.warehouseDashboard);
        await tester.pumpAndSettle();
        await tap(tester, find.text('Receiving'));
        expect(find.text('Receive shipment'), findsOneWidget);
        await tap(tester, find.text('Confirm receipt · 900 packs'));
        await tap(tester, find.text('Confirm receipt'));
        expect(find.text('Received · Awaiting QA release'), findsOneWidget);
        expect(repo.byId(id)?.lifecycle, OrderLifecycle.submitted);
        expect(repo.queued, isFalse);
        await tap(tester, find.byTooltip('Back'));
        await tap(
          tester,
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text('Inventory'),
          ),
        );
        expect(find.text('Inventory').hitTestable(), findsNWidgets(2));
        await tap(tester, find.text('Expiry alerts'));
        await tester.ensureVisible(find.byType(TextField));
        await tester.enterText(find.byType(TextField), 'AMX-2602');
        await tester.testTextInput.receiveAction(TextInputAction.search);
        await tester.pumpAndSettle();
        expect(find.text('Amoxicillin 500 mg'), findsOneWidget);
        await tester.enterText(find.byType(TextField), 'PND-2609');
        await tester.testTextInput.receiveAction(TextInputAction.search);
        await tester.pumpAndSettle();
        await reveal(tester, find.text('No matching stock'));
        await tap(tester, find.text('All stock'));
        await tap(tester, find.text('Panadol Advance 500 mg'));
        expect(find.text('Batch & expiry'), findsOneWidget);
        await tap(tester, find.text('Allocate FEFO batch'));
        expect(find.text('Pick & pack'), findsOneWidget);
        expect(
          find.text('Complete packing · 3 cartons').hitTestable(),
          findsOneWidget,
        );
        expect(
          tester
              .widget<ElevatedButton>(
                find.widgetWithText(
                  ElevatedButton,
                  'Complete packing · 3 cartons',
                ),
              )
              .onPressed,
          isNull,
        );
        expect(repo.byId(id)?.lifecycle, OrderLifecycle.submitted);
        for (var i = 0; i < 3; i++) {
          await tap(tester, find.text('Scan pack or bin barcode'));
        }
        expect(repo.byId(id)?.lifecycle, OrderLifecycle.submitted);
        expect(
          tester
              .widget<ElevatedButton>(
                find.widgetWithText(
                  ElevatedButton,
                  'Complete packing · 3 cartons',
                ),
              )
              .onPressed,
          isNull,
        );
        await tap(tester, find.text('Verify carton seals'));
        await tap(tester, find.text('Complete packing · 3 cartons'));
        expect(find.text('Ready for dispatch'), findsOneWidget);
        expect(repo.byId(id)?.lifecycle, OrderLifecycle.prepared);
        await tap(tester, find.text('Send to dispatch queue'));
        await tap(tester, find.text('Confirm handoff'));
        expect(repo.queued, isTrue);
        expect(nav.canPop(), isTrue);
        final queue = tester.element(find.byType(Scaffold));
        expect(ModalRoute.of(queue)?.settings.name, AppRoutes.assignmentQueue);
        expect(ModalRoute.of(queue)?.settings.arguments, isNull);
        nav.pop();
        await tester.pumpAndSettle();
        expect(find.text('Send to dispatch queue'), findsNothing);
        final openQueue = tester
            .widget<ElevatedButton>(
              find.widgetWithText(ElevatedButton, 'Open dispatch queue'),
            )
            .onPressed!;
        openQueue();
        openQueue();
        await tester.pumpAndSettle();
        expect(
          ModalRoute.of(tester.element(find.byType(Scaffold)))?.settings.name,
          AppRoutes.assignmentQueue,
        );
        nav.pop();
        await tester.pumpAndSettle();
        expect(find.text('Ready for dispatch'), findsOneWidget);
        await tap(tester, find.text('Account'));
        expect(find.text('Account & security'), findsOneWidget);
      },
    );
  }

  testWidgets('warehouse details reject absent, malformed and unknown IDs', (
    tester,
  ) async {
    final (nav, _) = await start(tester, const Size(320, 480));
    for (final (route, title) in [
      (AppRoutes.batchFefo, 'Medicine not found'),
      (AppRoutes.pickPack, 'Order not found'),
      (AppRoutes.dispatchReady, 'Order not found'),
    ]) {
      for (final args in [
        null,
        42,
        AppRoutes.medicineArgs('missing'),
        AppRoutes.orderArgs('missing'),
      ]) {
        nav.pushNamed(route, arguments: args);
        await tester.pumpAndSettle();
        expect(find.text(title).hitTestable(), findsOneWidget);
        await tap(tester, find.byTooltip('Back'));
        expect(find.text('Continue'), findsOneWidget);
      }
    }
  });
}

Future<(NavigatorState, OrderRepository)> start(
  WidgetTester tester,
  Size size,
) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(const BershamaApp());
  await tester.pumpAndSettle();
  final splash = tester.element(find.text('Continue'));
  return (Navigator.of(splash), splash.read<OrderRepository>());
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  await reveal(tester, finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

Future<void> reveal(WidgetTester tester, Finder finder) async {
  if (finder.hitTestable().evaluate().isEmpty) {
    if (finder.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        finder,
        95,
        scrollable: find.byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down,
        ),
      );
    }
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
  }
  expect(finder.hitTestable(), findsOneWidget);
}
