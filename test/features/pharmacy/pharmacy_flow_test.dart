import 'package:bershama_mobile/app.dart';
import 'package:bershama_mobile/core/constants/app_constants.dart';
import 'package:bershama_mobile/core/routes/app_routes.dart';
import 'package:bershama_mobile/data/repositories/order_repository.dart';
import 'package:bershama_mobile/state/cart_notifier.dart';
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
    testWidgets('pharmacy browses, edits, places and tracks at $size', (
      tester,
    ) async {
      final (nav, repo) = await start(tester, size);
      nav.pushNamed(AppRoutes.pharmacyDashboard);
      await tester.pumpAndSettle();
      await tap(tester, find.text('Catalog'));
      expect(find.text('Medicine catalog'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'AUG-1G-14');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      await tap(tester, find.text('Antibiotics'));
      await tap(tester, find.text('Augmentin'));
      expect(find.text('Medicine details'), findsOneWidget);
      expect(find.text('SKU AUG-1G-14'), findsOneWidget);
      await tap(tester, find.byTooltip('Increase quantity'));
      await tap(tester, find.text('Add 11 packs · EGP 2,475.00'));
      expect(find.text('Your cart'), findsOneWidget);
      await tap(tester, find.byTooltip('Decrease Augmentin quantity'));
      await tap(tester, find.text('Continue to checkout'));
      expect(find.text('Review & place order'), findsOneWidget);
      await tap(tester, find.text('Today, 04 Nov · 12:00–14:00'));
      await tap(tester, find.text('Today, 04 Nov · 14:00–16:00'));
      await tap(tester, find.text('Place order · EGP 4,050.00'));
      expect(
        find.text('Order confirmed').hitTestable(),
        findsAtLeastNWidgets(1),
      );
      expect(repo.deliverySlot, 'Today, 04 Nov · 14:00–16:00');
      expect(repo.byId(AppConstants.sharedOrderId)?.totalEgp, 4050);
      await tap(tester, find.text('View order details'));
      expect(find.text('Order tracking'), findsOneWidget);
      await tap(tester, find.text('Back to orders'));
      expect(find.text('Your orders'), findsOneWidget);
      await tap(tester, find.text(AppConstants.sharedOrderId));
      expect(find.text('Order tracking'), findsOneWidget);
      const id = AppConstants.sharedOrderId;
      expect(
        repo.completePacking(
          id,
          verifiedPacks: repo.linePacks,
          sealsVerified: true,
        ),
        isTrue,
      );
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
      expect(find.text('Your delivery is close'), findsOneWidget);
      expect(
        repo.confirmDelivery(
          id,
          recipient: 'Demo recipient',
          sealsVerified: true,
          signatureConfirmed: true,
          cashCollectedEgp: 4050,
        ),
        isTrue,
      );
      await tester.pumpAndSettle();
      expect(find.text('Delivery completed'), findsOneWidget);
      await tap(tester, find.byTooltip('Back'));
      await tap(
        tester,
        find.descendant(
          of: find.byType(ChoiceChip),
          matching: find.text('Delivered'),
        ),
      );
      expect(find.text(id), findsOneWidget);
      await tap(tester, find.text('Account'));
      expect(find.text('Account & security'), findsOneWidget);
    });
  }

  testWidgets('Back to orders keeps the original search, filter and stack', (
    tester,
  ) async {
    final (nav, _) = await start(tester, const Size(390, 844));
    nav.pushNamed(AppRoutes.pharmacyDashboard);
    await tester.pumpAndSettle();
    await tap(tester, find.text('Orders'));
    final active = find.widgetWithText(ChoiceChip, 'Active (4)');
    await tap(tester, active);
    await tester.enterText(find.byType(TextField), '0842');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    await tap(tester, find.text(AppConstants.sharedOrderId));
    await tap(tester, find.text('Back to orders'));
    expect(find.text('0842'), findsOneWidget);
    expect(tester.widget<ChoiceChip>(active).selected, isTrue);
    await tap(tester, find.byTooltip('Back'));
    expect(find.text('Good morning, Mariam'), findsOneWidget);
    expect(find.text('Your orders'), findsNothing);
  });

  testWidgets('tracking with malformed origin still opens order history', (
    tester,
  ) async {
    final (nav, _) = await start(tester, const Size(390, 844));
    nav.pushNamed(
      AppRoutes.orderTracking,
      arguments: {
        AppRoutes.argOrderId: AppConstants.sharedOrderId,
        AppRoutes.argOrigin: 42,
      },
    );
    await tester.pumpAndSettle();
    await tap(tester, find.text('Back to orders'));
    expect(find.text('Your orders'), findsOneWidget);
  });

  testWidgets('checkout explains oversized demo cargo without clearing cart', (
    tester,
  ) async {
    final (nav, repository) = await start(tester, const Size(390, 844));
    final cart = tester.element(find.text('Continue')).read<CartNotifier>();
    cart.setPacks('PND-500-24', 901);
    final original = repository.byId(AppConstants.sharedOrderId);
    nav.pushNamed(AppRoutes.checkout);
    await tester.pumpAndSettle();
    expect(find.textContaining('Too large for the demo fleet'), findsOneWidget);
    final place = find.widgetWithText(
      ElevatedButton,
      'Place order · EGP 41,052.00',
    );
    expect(tester.widget<ElevatedButton>(place).onPressed, isNull);
    await tester.tap(place);
    await tester.pumpAndSettle();
    expect(repository.byId(AppConstants.sharedOrderId), same(original));
    expect(cart.packsFor('PND-500-24'), 901);
  });

  testWidgets('pharmacy details reject absent, malformed and unknown IDs', (
    tester,
  ) async {
    final (nav, _) = await start(tester, const Size(320, 480));
    for (final (route, title) in [
      (AppRoutes.medicineDetail, 'Medicine not found'),
      (AppRoutes.orderConfirmation, 'Order not found'),
      (AppRoutes.orderTracking, 'Order not found'),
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
  if (finder.hitTestable().evaluate().isEmpty) {
    if (finder.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        finder,
        100,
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
  await tester.tap(finder);
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}
