import 'package:bershama_mobile/core/routes/app_routes.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('defines exactly the 30 Figma screens', () {
    expect(AppRoutes.allScreens.length, 30);
    expect(
      AppRoutes.allScreens.toSet().length,
      30,
      reason: 'no duplicate routes',
    );
  });

  test('common entry routes', () {
    expect(AppRoutes.splash, '/splash');
    expect(AppRoutes.signIn, '/sign-in');
    expect(AppRoutes.roleSelection, '/role-selection');
    expect(AppRoutes.notifications, '/notifications');
    expect(AppRoutes.account, '/account');
  });

  test('role routes', () {
    expect(AppRoutes.pharmacyDashboard, '/pharmacy/dashboard');
    expect(AppRoutes.medicineCatalog, '/pharmacy/catalog');
    expect(AppRoutes.cart, '/pharmacy/cart');
    expect(AppRoutes.orderTracking, '/pharmacy/order-tracking');
    expect(AppRoutes.warehouseDashboard, '/warehouse/dashboard');
    expect(AppRoutes.inventory, '/warehouse/inventory');
    expect(AppRoutes.dispatchReady, '/warehouse/dispatch-ready');
    expect(AppRoutes.dispatcherFleet, '/dispatcher/fleet');
    expect(AppRoutes.assignmentQueue, '/dispatcher/queue');
    expect(AppRoutes.shipmentMonitoring, '/dispatcher/monitoring');
    expect(AppRoutes.driverDashboard, '/driver/dashboard');
    expect(AppRoutes.currentStop, '/driver/current-stop');
    expect(AppRoutes.proofOfDelivery, '/driver/proof-of-delivery');
    expect(AppRoutes.completedReceipt, '/driver/completed-receipt');
  });
}
