import 'package:bershama_mobile/core/constants/app_constants.dart';
import 'package:bershama_mobile/core/routes/app_routes.dart';
import 'package:bershama_mobile/core/widgets/screen_stub.dart';
import 'package:bershama_mobile/data/repositories/order_repository.dart';
import 'package:bershama_mobile/features/common/account_security_screen.dart';
import 'package:bershama_mobile/features/common/notifications_screen.dart';
import 'package:bershama_mobile/features/common/role_selection_screen.dart';
import 'package:bershama_mobile/features/common/sign_in_screen.dart';
import 'package:bershama_mobile/features/common/splash_screen.dart';
import 'package:bershama_mobile/features/dispatcher/assignment_queue_screen.dart';
import 'package:bershama_mobile/features/dispatcher/dispatcher_shell.dart';
import 'package:bershama_mobile/features/dispatcher/route_plan_screen.dart';
import 'package:bershama_mobile/features/dispatcher/shipment_assignment_screen.dart';
import 'package:bershama_mobile/features/dispatcher/shipment_monitoring_screen.dart';
import 'package:bershama_mobile/features/driver/assigned_route_screen.dart';
import 'package:bershama_mobile/features/driver/completed_receipt_screen.dart';
import 'package:bershama_mobile/features/driver/current_stop_screen.dart';
import 'package:bershama_mobile/features/driver/delivery_details_screen.dart';
import 'package:bershama_mobile/features/driver/driver_shell.dart';
import 'package:bershama_mobile/features/driver/proof_of_delivery_screen.dart';
import 'package:bershama_mobile/features/pharmacy/cart_screen.dart';
import 'package:bershama_mobile/features/pharmacy/checkout_screen.dart';
import 'package:bershama_mobile/features/pharmacy/medicine_catalog_screen.dart';
import 'package:bershama_mobile/features/pharmacy/medicine_detail_screen.dart';
import 'package:bershama_mobile/features/pharmacy/order_confirmation_screen.dart';
import 'package:bershama_mobile/features/pharmacy/order_list_screen.dart';
import 'package:bershama_mobile/features/pharmacy/order_tracking_screen.dart';
import 'package:bershama_mobile/features/pharmacy/pharmacy_shell.dart';
import 'package:bershama_mobile/features/warehouse/batch_fefo_screen.dart';
import 'package:bershama_mobile/features/warehouse/dispatch_ready_screen.dart';
import 'package:bershama_mobile/features/warehouse/incoming_receiving_screen.dart';
import 'package:bershama_mobile/features/warehouse/inventory_screen.dart';
import 'package:bershama_mobile/features/warehouse/pick_pack_screen.dart';
import 'package:bershama_mobile/features/warehouse/warehouse_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'app_test_support.dart';

const _id = AppConstants.sharedOrderId;
final _order = AppRoutes.orderArgs(_id);
final _medicine = AppRoutes.medicineArgs('PND-500-24');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final cases = [
    const _Screen(AppRoutes.splash, SplashScreen, 'Continue', back: false),
    const _Screen(
      AppRoutes.signIn,
      SignInScreen,
      'Welcome to BERSHAMA',
      back: false,
    ),
    const _Screen(
      AppRoutes.roleSelection,
      RoleSelectionScreen,
      'Choose your workspace',
      back: false,
    ),
    const _Screen(
      AppRoutes.notifications,
      NotificationsScreen,
      'Notifications',
    ),
    const _Screen(
      AppRoutes.account,
      AccountSecurityScreen,
      'Account & security',
    ),
    const _Screen(
      AppRoutes.pharmacyDashboard,
      PharmacyShell,
      'Good morning, Mariam',
    ),
    const _Screen(
      AppRoutes.medicineCatalog,
      MedicineCatalogScreen,
      'Medicine catalog',
    ),
    _Screen(
      AppRoutes.medicineDetail,
      MedicineDetailScreen,
      'Medicine details',
      args: _medicine,
    ),
    const _Screen(AppRoutes.cart, CartScreen, 'Your cart'),
    const _Screen(AppRoutes.checkout, CheckoutScreen, 'Review & place order'),
    _Screen(
      AppRoutes.orderConfirmation,
      OrderConfirmationScreen,
      'View order details',
      args: _order,
    ),
    const _Screen(AppRoutes.orderList, OrderListScreen, 'Your orders'),
    _Screen(
      AppRoutes.orderTracking,
      OrderTrackingScreen,
      'Order tracking',
      args: _order,
    ),
    const _Screen(
      AppRoutes.warehouseDashboard,
      WarehouseShell,
      'El Obour operations',
    ),
    const _Screen(AppRoutes.inventory, InventoryScreen, 'Inventory'),
    _Screen(
      AppRoutes.batchFefo,
      BatchFefoScreen,
      'Batch & expiry',
      args: _medicine,
    ),
    const _Screen(
      AppRoutes.incomingReceiving,
      IncomingReceivingScreen,
      'Receive shipment',
    ),
    _Screen(AppRoutes.pickPack, PickPackScreen, 'Pick & pack', args: _order),
    _Screen(
      AppRoutes.dispatchReady,
      DispatchReadyScreen,
      'Ready for dispatch',
      args: _order,
      stage: _Stage.packed,
    ),
    const _Screen(
      AppRoutes.dispatcherFleet,
      DispatcherShell,
      'Cairo fleet control',
    ),
    const _Screen(
      AppRoutes.assignmentQueue,
      AssignmentQueueScreen,
      'Pending deliveries',
      stage: _Stage.queued,
    ),
    _Screen(
      AppRoutes.shipmentAssignment,
      ShipmentAssignmentScreen,
      'Confirm assignment to CE-04',
      args: _order,
      stage: _Stage.queued,
    ),
    _Screen(
      AppRoutes.routePlan,
      RoutePlanScreen,
      'Release route to driver',
      args: _order,
      stage: _Stage.assigned,
    ),
    _Screen(
      AppRoutes.shipmentMonitoring,
      ShipmentMonitoringScreen,
      'Shipment monitoring',
      args: _order,
      stage: _Stage.released,
    ),
    const _Screen(
      AppRoutes.driverDashboard,
      DriverShell,
      'Let’s deliver, Ahmed',
      back: false,
      stage: _Stage.released,
    ),
    const _Screen(
      AppRoutes.assignedRoute,
      DriverRouteStopsScreen,
      'Your route & stops',
      stage: _Stage.released,
    ),
    _Screen(
      AppRoutes.currentStop,
      DriverCurrentStopScreen,
      'Next: Al Shifa Pharmacy',
      args: _order,
      stage: _Stage.released,
    ),
    _Screen(
      AppRoutes.deliveryDetails,
      DriverDeliveryDetailsScreen,
      'Delivery details',
      args: _order,
      stage: _Stage.released,
    ),
    _Screen(
      AppRoutes.proofOfDelivery,
      DriverProofOfDeliveryScreen,
      'Confirm delivery & cash collection',
      args: _order,
      stage: _Stage.released,
    ),
    _Screen(
      AppRoutes.completedReceipt,
      DriverCompletedReceiptScreen,
      'Delivery completed',
      args: _order,
      stage: _Stage.delivered,
    ),
  ];
  setUpAll(() async {
    // Keep the independent expectations in step with the route inventory.
    expect(
      cases.map((screen) => screen.route),
      unorderedEquals(AppRoutes.allScreens),
    );
    expect(cases, hasLength(30));
    await loadBundledFonts();
  });

  for (final screen in cases) {
    testWidgets('${screen.route} renders at 390×844 and 320×480', (
      tester,
    ) async {
      for (final size in [const Size(390, 844), const Size(320, 480)]) {
        final scenario = '${screen.route} at $size';
        await mountApp(tester, size);
        final splash = tester.element(find.byType(SplashScreen));
        _seed(splash.read<OrderRepository>(), screen.stage);
        if (screen.route != AppRoutes.splash) {
          Navigator.of(splash).pushNamed(screen.route, arguments: screen.args);
          await settle(tester, scenario);
        }

        final page = find.byType(screen.type);
        expect(page, findsOneWidget, reason: scenario);
        expect(
          ModalRoute.of(tester.element(page))?.settings.name,
          screen.route,
        );
        expect(find.byType(ScreenStub), findsNothing, reason: scenario);
        expect(
          find.text(screen.visibleText).hitTestable(),
          findsWidgets,
          reason: scenario,
        );
        final back = find.byTooltip('Back').hitTestable();
        expect(
          back,
          screen.back ? findsOneWidget : findsNothing,
          reason: scenario,
        );
        if (screen.back) {
          await tester.tap(back);
          await settle(tester, '$scenario after Back');
          expect(
            find.text('Continue').hitTestable(),
            findsOneWidget,
            reason: scenario,
          );
        }
        // Each viewport starts with a fresh app and repository.
        await tester.pumpWidget(const SizedBox.shrink());
        await settle(tester, '$scenario after unmount');
      }
    });
  }
}

enum _Stage { submitted, packed, queued, assigned, released, delivered }

// Set up only enough demo state to render each deep link's working UI.
// The separate order journey intentionally never uses this fixture.
void _seed(OrderRepository repository, _Stage stage) {
  if (stage == _Stage.submitted) return;
  expect(
    repository.completePacking(
      _id,
      verifiedPacks: repository.linePacks,
      sealsVerified: true,
    ),
    isTrue,
  );
  if (stage == _Stage.packed) return;
  expect(repository.enqueue(_id), isTrue);
  if (stage == _Stage.queued) return;
  expect(
    repository.assign(
      _id,
      driverId: 'Ahmed Hassan',
      vehicleId: 'CAI-214',
      routeId: 'CE-04',
    ),
    isTrue,
  );
  if (stage == _Stage.assigned) return;
  expect(repository.releaseRoute(_id), isTrue);
  if (stage == _Stage.released) return;
  expect(
    repository.confirmDelivery(
      _id,
      recipient: 'Demo route recipient',
      sealsVerified: true,
      signatureConfirmed: true,
      cashCollectedEgp: 4050,
    ),
    isTrue,
  );
}

class _Screen {
  const _Screen(
    this.route,
    this.type,
    this.visibleText, {
    this.back = true,
    this.args,
    this.stage = _Stage.submitted,
  });

  final String route;
  final Type type;
  final String visibleText;
  final bool back;
  final Object? args;
  final _Stage stage;
}
