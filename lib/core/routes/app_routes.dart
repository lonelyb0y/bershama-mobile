/// Named routes. Single source of truth (requirement 2.2 / T3).
/// Exactly the 30 Figma screens + shared access. See plan Appendix B.
abstract final class AppRoutes {
  // ---- Common (01-05) ----
  static const String splash = '/splash'; // 01 Branded splash
  static const String signIn = '/sign-in'; // 02 Sign in
  // Demo-only supplement, not part of the 30 approved Figma screens.
  static const String signUp = '/sign-up';
  static const String roleSelection = '/role-selection'; // 03 Role selection
  static const String notifications = '/notifications'; // 04 Notifications
  static const String account = '/account'; // 05 Account & security

  // ---- Pharmacy Manager (06-13) ----
  static const String pharmacyDashboard = '/pharmacy/dashboard'; // 06
  static const String medicineCatalog = '/pharmacy/catalog'; // 07
  static const String medicineDetail = '/pharmacy/medicine-detail'; // 08
  static const String cart = '/pharmacy/cart'; // 09
  static const String checkout = '/pharmacy/checkout'; // 10
  static const String orderConfirmation = '/pharmacy/order-confirmation'; // 11
  static const String orderList = '/pharmacy/orders'; // 12
  static const String orderTracking = '/pharmacy/order-tracking'; // 13

  // ---- Warehouse / Hub Administrator (14-19) ----
  static const String warehouseDashboard = '/warehouse/dashboard'; // 14
  static const String inventory = '/warehouse/inventory'; // 15
  static const String batchFefo = '/warehouse/batch-fefo'; // 16
  static const String incomingReceiving = '/warehouse/incoming-receiving'; // 17
  static const String pickPack = '/warehouse/pick-pack'; // 18
  static const String dispatchReady = '/warehouse/dispatch-ready'; // 19

  // ---- Logistics Dispatcher (20-24) ----
  static const String dispatcherFleet = '/dispatcher/fleet'; // 20
  static const String assignmentQueue = '/dispatcher/queue'; // 21
  static const String shipmentAssignment = '/dispatcher/assignment'; // 22
  static const String routePlan = '/dispatcher/route-plan'; // 23
  static const String shipmentMonitoring = '/dispatcher/monitoring'; // 24

  // ---- Delivery Driver (25-30) ----
  static const String driverDashboard = '/driver/dashboard'; // 25
  static const String assignedRoute = '/driver/route'; // 26
  static const String currentStop = '/driver/current-stop'; // 27
  static const String deliveryDetails = '/driver/delivery-details'; // 28
  static const String proofOfDelivery = '/driver/proof-of-delivery'; // 29
  static const String completedReceipt = '/driver/completed-receipt'; // 30

  /// All 30 screen routes (exactly 30; 01-30).
  static const List<String> allScreens = <String>[
    splash,
    signIn,
    roleSelection,
    notifications,
    account,
    pharmacyDashboard,
    medicineCatalog,
    medicineDetail,
    cart,
    checkout,
    orderConfirmation,
    orderList,
    orderTracking,
    warehouseDashboard,
    inventory,
    batchFefo,
    incomingReceiving,
    pickPack,
    dispatchReady,
    dispatcherFleet,
    assignmentQueue,
    shipmentAssignment,
    routePlan,
    shipmentMonitoring,
    driverDashboard,
    assignedRoute,
    currentStop,
    deliveryDetails,
    proofOfDelivery,
    completedReceipt,
  ];

  /// Route argument keys.
  static const String argMedicineId = 'medicineId';
  static const String argOrderId = 'orderId';
  static const String argOrigin = 'origin';

  static Map<String, String> medicineArgs(String id) => {argMedicineId: id};
  static Map<String, String> orderArgs(String id, {String? origin}) => {
    argOrderId: id,
    argOrigin: ?origin,
  };

  static String? readId(Object? args, String key) {
    if (args is! Map<Object?, Object?>) return null;
    final id = args[key];
    if (id is! String) return null;
    final trimmed = id.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
