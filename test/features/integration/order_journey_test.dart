import 'package:bershama_mobile/core/routes/app_routes.dart';
import 'package:bershama_mobile/core/widgets/app_card.dart';
import 'package:bershama_mobile/core/widgets/status_chip.dart';
import 'package:bershama_mobile/data/repositories/order_repository.dart';
import 'package:bershama_mobile/models/order_status.dart';
import 'package:bershama_mobile/state/session_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'app_test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadBundledFonts);

  testWidgets('one app carries the checked-out order through all four roles', (
    tester,
  ) async {
    await mountApp(tester, const Size(390, 844));
    final repository = tester
        .element(find.text('Continue'))
        .read<OrderRepository>();

    await _tapText(tester, 'Continue');
    await _signIn(tester, 'Pharmacy Manager');
    await _tapTab(tester, 'Catalog');
    await _tap(tester, find.textContaining('View cart ·'));
    // Change the seed order so a role reading stale demo values cannot pass.
    await _tap(tester, find.byTooltip('Increase Augmentin quantity'));
    await _tapText(tester, 'Continue to checkout');
    await _tapText(tester, 'Today, 04 Nov · 12:00–14:00');
    const slot = 'Today, 04 Nov · 14:00–16:00';
    await _tapText(tester, slot);
    await _tapText(tester, 'Place order · EGP 4,275.00');
    final confirmation = tester.element(find.text('View order details'));
    final route = ModalRoute.of(confirmation)!.settings;
    expect(route.name, AppRoutes.orderConfirmation);
    final id = AppRoutes.readId(route.arguments, AppRoutes.argOrderId)!;
    expect(id, '#BS-261104-0842');
    expect(
      find.text('Order $id is shared with the demo El Obour warehouse.'),
      findsOneWidget,
    );
    expect(repository.deliverySlot, slot);
    expect(repository.byId(id)?.packCount, 46);
    expect(repository.byId(id)?.totalEgp, 4275);
    expect(repository.byId(id)?.lifecycle, OrderLifecycle.submitted);

    await _tapText(tester, 'View order details');
    await _tapText(tester, 'Back to orders');
    await _switchRole(tester, repository, 'Warehouse or Hub Administrator');
    await _tapText(tester, 'Pick order #0842');
    expect(find.text('$id · Al Shifa Pharmacy'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await _tapText(tester, 'Scan pack or bin barcode');
    }
    expect(find.text('46 / 46 packs scanned'), findsOneWidget);
    await _tapText(tester, 'Verify carton seals');
    await _tapText(tester, 'Complete packing · 4 cartons');
    expect(repository.byId(id)?.lifecycle, OrderLifecycle.prepared);
    expect(repository.queued, isFalse);
    await _tapText(tester, 'Send to dispatch queue');
    await _tapText(tester, 'Confirm handoff');
    expect(find.text('Pending deliveries'), findsOneWidget);
    expect(repository.queued, isTrue);

    await _switchRole(tester, repository, 'Logistics Dispatcher');
    await _tapTab(tester, 'Queue');
    await _tapText(tester, 'Assign shipment');
    await _tapText(tester, 'Confirm assignment to CE-04');
    expect(repository.assignment?.driverId, 'Ahmed Hassan');
    expect(repository.byId(id)?.lifecycle, OrderLifecycle.prepared);
    await _reveal(tester, find.textContaining(slot));
    expect(find.textContaining('ETA not available'), findsWidgets);
    expect(find.textContaining('12:15'), findsNothing);
    await _reveal(tester, find.text('Route reviewed'));
    expect(find.textContaining('13:05'), findsNothing);
    await _tapText(tester, 'Release route to driver');
    expect(find.text('Shipment monitoring'), findsOneWidget);
    expect(repository.byId(id)?.lifecycle, OrderLifecycle.dispatched);
    await _reveal(tester, find.text(slot));
    expect(find.text('ETA not available'), findsOneWidget);
    expect(find.text('On time'), findsNothing);
    expect(find.text('12:15'), findsNothing);
    await _reveal(
      tester,
      find.text('Demo telemetry · No live vehicle or sensor connection'),
    );
    expect(find.textContaining('Traffic advisory'), findsNothing);
    expect(find.textContaining('breach expected'), findsNothing);
    await _tap(tester, find.byTooltip('Back'));

    await _switchRole(tester, repository, 'Delivery Driver');
    await _reveal(tester, find.textContaining(slot));
    expect(find.textContaining('ETA not available'), findsOneWidget);
    expect(find.textContaining('12:15'), findsNothing);
    await _tapTab(tester, 'Route');
    await _reveal(tester, find.textContaining(slot));
    expect(find.textContaining('ETA not available'), findsWidgets);
    expect(find.textContaining('12:15'), findsNothing);
    await _reveal(tester, find.text('Return to El Obour hub'));
    expect(find.text('Estimated 13:05'), findsNothing);
    expect(find.textContaining('ETA 12:40'), findsNothing);
    await _tapText(tester, 'Open current stop');
    await _reveal(tester, find.text(slot));
    expect(find.text('ETA not available'), findsOneWidget);
    expect(find.textContaining('12:15'), findsNothing);
    await _tapText(tester, 'I’ve arrived · View delivery');
    expect(find.text('$id · SH-1104-27'), findsOneWidget);
    await _tapText(tester, 'Collect proof of delivery');
    const confirmProof = 'Confirm delivery & cash collection';
    await _tapText(tester, confirmProof);
    expect(find.text('Incomplete proof'), findsOneWidget);
    expect(repository.proof, isNull);
    await _tapText(tester, 'OK');
    const recipient = 'Demo Journey Recipient';
    await _enterProof(tester, 'Recipient name', recipient);
    await _tapText(tester, '4 of 4 cartons received');
    await _tapText(tester, 'Cash payment collected');
    await _enterProof(tester, 'Cash collected (EGP)', '4275.00');
    await _tapText(tester, 'Use sample signature');
    await _tapText(tester, confirmProof);
    expect(find.text('Delivery completed'), findsOneWidget);
    expect(find.text(id), findsOneWidget);
    expect(find.text(recipient), findsOneWidget);
    expect(repository.proof, (recipient: recipient, cashCollectedEgp: 4275));
    expect(repository.byId(id)?.lifecycle, OrderLifecycle.delivered);

    await _switchRole(tester, repository, 'Pharmacy Manager');
    await _tapTab(tester, 'Orders');
    expect(find.text('Your orders'), findsOneWidget);
    await _tap(tester, find.widgetWithText(ChoiceChip, 'Delivered'));
    final deliveredRow = find.ancestor(
      of: find.text(id),
      matching: find.byType(AppCard),
    );
    expect(
      find
          .descendant(
            of: deliveredRow,
            matching: find.widgetWithText(StatusChip, 'Delivered'),
          )
          .hitTestable(),
      findsOneWidget,
    );
    await _tapText(tester, id);
    expect(find.text('Delivery completed'), findsOneWidget);
    expect(find.text('$id · SH-1104-27').hitTestable(), findsOneWidget);
    expect(
      find.widgetWithText(StatusChip, 'Delivered').hitTestable(),
      findsOneWidget,
    );
  });
}

Future<void> _signIn(WidgetTester tester, String role) async {
  await _tapText(tester, 'Sign in securely');
  expect(find.text('Choose your workspace'), findsOneWidget);
  await _tapText(tester, role);
}

Future<void> _switchRole(
  WidgetTester tester,
  OrderRepository repository,
  String role,
) async {
  await _tapTab(tester, 'Account');
  expect(find.text('Account & security'), findsOneWidget);
  await _tapText(tester, 'Sign out');
  final signIn = tester.element(find.text('Welcome to BERSHAMA'));
  expect(Navigator.of(signIn).canPop(), isFalse);
  expect(signIn.read<SessionNotifier>().user, isNull);
  expect(signIn.read<OrderRepository>(), same(repository));
  await _signIn(tester, role);
}

Future<void> _tapTab(WidgetTester tester, String label) => _tap(
  tester,
  find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
);

Future<void> _tapText(WidgetTester tester, String label) =>
    _tap(tester, find.text(label));

Future<void> _tap(WidgetTester tester, Finder target) async {
  await _reveal(tester, target);
  await tester.tap(target.hitTestable());
  await settle(tester, 'after tapping $target');
}

Future<void> _enterProof(
  WidgetTester tester,
  String label,
  String value,
) async {
  final field = find.widgetWithText(TextField, label);
  await _reveal(tester, field);
  await tester.enterText(field, value);
  await settle(tester, 'after editing $label');
}

Future<void> _reveal(WidgetTester tester, Finder target) async {
  if (target.hitTestable().evaluate().isEmpty) {
    if (target.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        target,
        100,
        scrollable: find.byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down,
        ),
      );
    }
    await tester.ensureVisible(target);
    await settle(tester, 'while revealing $target');
  }
  expect(target.hitTestable(), findsOneWidget);
}
