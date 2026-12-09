import 'package:flutter/material.dart';

import '../../features/common/account_security_screen.dart';
import '../../features/common/notifications_screen.dart';
import '../../features/common/role_selection_screen.dart';
import '../../features/common/sign_in_screen.dart';
import '../../features/common/sign_up_screen.dart';
import '../../features/common/splash_screen.dart';
import '../../features/dispatcher/assignment_queue_screen.dart';
import '../../features/dispatcher/dispatcher_shell.dart';
import '../../features/dispatcher/route_plan_screen.dart';
import '../../features/dispatcher/shipment_assignment_screen.dart';
import '../../features/dispatcher/shipment_monitoring_screen.dart';
import '../../features/driver/assigned_route_screen.dart';
import '../../features/driver/completed_receipt_screen.dart';
import '../../features/driver/current_stop_screen.dart';
import '../../features/driver/delivery_details_screen.dart';
import '../../features/driver/driver_shell.dart';
import '../../features/driver/proof_of_delivery_screen.dart';
import '../../features/pharmacy/cart_screen.dart';
import '../../features/pharmacy/checkout_screen.dart';
import '../../features/pharmacy/medicine_catalog_screen.dart';
import '../../features/pharmacy/medicine_detail_screen.dart';
import '../../features/pharmacy/order_confirmation_screen.dart';
import '../../features/pharmacy/order_list_screen.dart';
import '../../features/pharmacy/order_tracking_screen.dart';
import '../../features/pharmacy/pharmacy_shell.dart';
import '../../features/warehouse/batch_fefo_screen.dart';
import '../../features/warehouse/dispatch_ready_screen.dart';
import '../../features/warehouse/incoming_receiving_screen.dart';
import '../../features/warehouse/inventory_screen.dart';
import '../../features/warehouse/pick_pack_screen.dart';
import '../../features/warehouse/warehouse_shell.dart';
import '../../models/role.dart';
import '../widgets/screen_stub.dart';
import 'app_routes.dart';

/// Routing. Named routes; unknown → stub; back navigation preserved.
abstract final class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final String name = settings.name ?? AppRoutes.splash;

    switch (name) {
      // Common
      case AppRoutes.splash:
        return _page(const SplashScreen(), settings);
      case AppRoutes.signIn:
        return _page(const SignInScreen(), settings);
      case AppRoutes.signUp:
        return _page(const SignUpScreen(), settings);
      case AppRoutes.roleSelection:
        return _page(const RoleSelectionScreen(), settings);
      case AppRoutes.notifications:
        return _page(const NotificationsScreen(), settings);
      case AppRoutes.account:
        return _page(const AccountSecurityScreen(), settings);

      // Role dashboards and workflow screens.
      case AppRoutes.pharmacyDashboard:
        return _page(const PharmacyShell(), settings);
      case AppRoutes.medicineCatalog:
        return _page(const MedicineCatalogScreen(), settings);
      case AppRoutes.medicineDetail:
        return _page(
          MedicineDetailScreen(
            medicineId: AppRoutes.readId(
              settings.arguments,
              AppRoutes.argMedicineId,
            ),
          ),
          settings,
        );
      case AppRoutes.cart:
        return _page(const CartScreen(), settings);
      case AppRoutes.checkout:
        return _page(const CheckoutScreen(), settings);
      case AppRoutes.orderConfirmation:
        return _page(
          OrderConfirmationScreen(
            orderId: AppRoutes.readId(settings.arguments, AppRoutes.argOrderId),
          ),
          settings,
        );
      case AppRoutes.orderList:
        return _page(const OrderListScreen(), settings);
      case AppRoutes.orderTracking:
        return _page(
          OrderTrackingScreen(
            orderId: AppRoutes.readId(settings.arguments, AppRoutes.argOrderId),
            fromOrderList:
                AppRoutes.readId(settings.arguments, AppRoutes.argOrigin) ==
                AppRoutes.orderList,
          ),
          settings,
        );
      case AppRoutes.warehouseDashboard:
        return _page(const WarehouseShell(), settings);
      case AppRoutes.inventory:
        return _page(const InventoryScreen(), settings);
      case AppRoutes.batchFefo:
        return _page(
          BatchFefoScreen(
            medicineId: AppRoutes.readId(
              settings.arguments,
              AppRoutes.argMedicineId,
            ),
          ),
          settings,
        );
      case AppRoutes.incomingReceiving:
        return _page(const IncomingReceivingScreen(), settings);
      case AppRoutes.pickPack:
        return _page(
          PickPackScreen(
            orderId: AppRoutes.readId(settings.arguments, AppRoutes.argOrderId),
          ),
          settings,
        );
      case AppRoutes.dispatchReady:
        return _page(
          DispatchReadyScreen(
            orderId: AppRoutes.readId(settings.arguments, AppRoutes.argOrderId),
          ),
          settings,
        );
      case AppRoutes.dispatcherFleet:
        return _page(const DispatcherShell(), settings);
      case AppRoutes.assignmentQueue:
        return _page(const AssignmentQueueScreen(), settings);
      case AppRoutes.shipmentAssignment:
        return _page(
          ShipmentAssignmentScreen(
            orderId: AppRoutes.readId(settings.arguments, AppRoutes.argOrderId),
          ),
          settings,
        );
      case AppRoutes.routePlan:
        return _page(
          RoutePlanScreen(
            orderId: AppRoutes.readId(settings.arguments, AppRoutes.argOrderId),
          ),
          settings,
        );
      case AppRoutes.shipmentMonitoring:
        return _page(
          ShipmentMonitoringScreen(
            orderId: AppRoutes.readId(settings.arguments, AppRoutes.argOrderId),
          ),
          settings,
        );
      case AppRoutes.driverDashboard:
        return _page(const DriverShell(), settings);
      case AppRoutes.assignedRoute:
        return _page(const DriverRouteStopsScreen(), settings);
      case AppRoutes.currentStop:
      case AppRoutes.deliveryDetails:
      case AppRoutes.proofOfDelivery:
      case AppRoutes.completedReceipt:
        final orderId = AppRoutes.readId(
          settings.arguments,
          AppRoutes.argOrderId,
        );
        final screen = switch (name) {
          AppRoutes.currentStop => DriverCurrentStopScreen(orderId: orderId),
          AppRoutes.deliveryDetails => DriverDeliveryDetailsScreen(
            orderId: orderId,
          ),
          AppRoutes.proofOfDelivery => DriverProofOfDeliveryScreen(
            orderId: orderId,
          ),
          _ => DriverCompletedReceiptScreen(orderId: orderId),
        };
        return _page(screen, settings);
    }

    // Registered-but-not-yet-implemented screens → titled stub (no crash).
    if (AppRoutes.allScreens.contains(name)) {
      return _page(ScreenStub(title: _titleFor(name)), settings);
    }
    return _page(ScreenStub(title: 'Not found', unknown: name), settings);
  }

  static MaterialPageRoute<dynamic> _page(Widget child, RouteSettings s) =>
      MaterialPageRoute<dynamic>(settings: s, builder: (_) => child);

  static String _titleFor(String route) => route
      .split('/')
      .where((p) => p.isNotEmpty)
      .map((p) => p.replaceAll('-', ' '))
      .join(' · ');

  /// Route into a role dashboard (screen 03).
  static String dashboardFor(Role role) => switch (role) {
    Role.pharmacyManager => AppRoutes.pharmacyDashboard,
    Role.warehouseAdmin => AppRoutes.warehouseDashboard,
    Role.dispatcher => AppRoutes.dispatcherFleet,
    Role.driver => AppRoutes.driverDashboard,
  };
}
