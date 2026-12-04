import 'package:flutter/foundation.dart';

import '../../core/constants/app_constants.dart';
import '../../models/order.dart';
import '../../models/order_status.dart';
import '../mock/mock_medicines.dart';
import '../mock/mock_orders.dart';

/// In-memory order state shared by every role. Only the demo row is mutable.
class OrderRepository extends ChangeNotifier {
  static const _demoId = AppConstants.sharedOrderId;
  static const _deliveryFeeEgp = 60;
  // Demo estimate: 15 packs per carton (round up) and the seed's
  // average weight per pack. No medicine-specific weights are available.
  static const _packsPerCarton =
      AppConstants.sharedOrderPacks ~/ AppConstants.sharedOrderCartons;
  static const _seedPacks = {
    'PND-500-24': 20,
    'AUG-1G-14': 10,
    'GLU-500-50': 15,
  };

  Order _sharedOrder = mockOrders
      .firstWhere((o) => o.id == _demoId)
      .copyWith(
        status: OrderStatus.confirmed,
        lifecycle: OrderLifecycle.submitted,
        nextAction: 'Pick & pack',
      );
  Map<String, int> _linePacks = _seedPacks;
  String _deliverySlot = 'Today, 04 Nov · 12:00–14:00';
  bool _placed = false;
  bool _queued = false;
  ({String driverId, String vehicleId, String routeId})? _assignment;
  ({String recipient, num cashCollectedEgp})? _proof;
  String? _problemReason;

  List<Order> get orders => List<Order>.unmodifiable(
    mockOrders.map((order) => order.id == _demoId ? _sharedOrder : order),
  );
  Map<String, int> get linePacks => _linePacks;
  String get deliverySlot => _deliverySlot;
  bool get queued => _queued;
  ({String driverId, String vehicleId, String routeId})? get assignment =>
      _assignment;
  ({String recipient, num cashCollectedEgp})? get proof => _proof;
  String? get problemReason => _problemReason;

  Order? byId(String id) {
    if (id == _demoId) return _sharedOrder;
    for (final o in mockOrders) {
      if (o.id == id) return o;
    }
    return null;
  }

  Future<List<Order>> fetchAll() async => orders;
  Future<Order?> fetchById(String id) async => byId(id);
  Future<Order?> fetchSharedOrder() => fetchById(_demoId);

  Order? placeDemoOrder(
    Map<String, int> packsByMedicineId, {
    required String deliverySlot,
  }) {
    final slot = deliverySlot.trim();
    if (_placed ||
        _sharedOrder.lifecycle != OrderLifecycle.submitted ||
        packsByMedicineId.isEmpty ||
        slot.isEmpty) {
      return null;
    }

    final normalized = <String, int>{};
    var packCount = 0;
    num subtotal = 0;
    for (final entry in packsByMedicineId.entries) {
      final id = entry.key.trim();
      final packs = entry.value;
      if (packs <= 0 || normalized.containsKey(id)) return null;
      final index = mockMedicines.indexWhere((medicine) => medicine.id == id);
      if (index < 0) return null;
      final medicine = mockMedicines[index];
      if (packs > medicine.availablePacks) return null;
      normalized[id] = packs;
      packCount += packs;
      subtotal += packs * medicine.unitPriceEgp;
    }

    final placed = _sharedOrder.copyWith(
      itemCount: normalized.length,
      packCount: packCount,
      totalEgp: subtotal + _deliveryFeeEgp,
      cartons: (packCount + _packsPerCarton - 1) ~/ _packsPerCarton,
      weightKg:
          AppConstants.sharedOrderWeightKg *
          (packCount / AppConstants.sharedOrderPacks),
    );
    _sharedOrder = placed;
    _linePacks = Map.unmodifiable(normalized);
    _deliverySlot = slot;
    _placed = true;
    notifyListeners();
    return placed;
  }

  bool completePacking(
    String id, {
    required Map<String, int> verifiedPacks,
    required bool sealsVerified,
  }) {
    if (!_isAt(id, OrderLifecycle.submitted) ||
        !sealsVerified ||
        !mapEquals(verifiedPacks, _linePacks)) {
      return false;
    }
    _sharedOrder = _sharedOrder.copyWith(
      lifecycle: OrderLifecycle.prepared,
      status: OrderStatus.picking,
      nextAction: 'View order →',
    );
    notifyListeners();
    return true;
  }

  bool enqueue(String id) {
    if (!_isAt(id, OrderLifecycle.prepared) || _queued) return false;
    _queued = true;
    notifyListeners();
    return true;
  }

  bool assign(
    String id, {
    required String driverId,
    required String vehicleId,
    required String routeId,
  }) {
    if (!_isAt(id, OrderLifecycle.prepared) ||
        !_queued ||
        _assignment != null ||
        driverId != 'Ahmed Hassan' ||
        (vehicleId != AppConstants.sharedVehicle && vehicleId != 'CAI-306') ||
        routeId != AppConstants.sharedRouteId) {
      return false;
    }
    _assignment = (driverId: driverId, vehicleId: vehicleId, routeId: routeId);
    notifyListeners();
    return true;
  }

  bool releaseRoute(String id) {
    if (!_isAt(id, OrderLifecycle.prepared) || _assignment == null) {
      return false;
    }
    _sharedOrder = _sharedOrder.copyWith(
      lifecycle: OrderLifecycle.dispatched,
      status: OrderStatus.inTransit,
      nextAction: 'Track delivery →',
    );
    notifyListeners();
    return true;
  }

  bool confirmDelivery(
    String id, {
    required String recipient,
    required bool sealsVerified,
    required bool signatureConfirmed,
    required num cashCollectedEgp,
  }) {
    final name = recipient.trim();
    if (!_isAt(id, OrderLifecycle.dispatched) ||
        name.isEmpty ||
        !sealsVerified ||
        !signatureConfirmed ||
        cashCollectedEgp != (_sharedOrder.cod ? _sharedOrder.totalEgp : 0)) {
      return false;
    }
    _proof = (recipient: name, cashCollectedEgp: cashCollectedEgp);
    _sharedOrder = _sharedOrder.copyWith(
      lifecycle: OrderLifecycle.delivered,
      status: OrderStatus.delivered,
      recipientName: name,
      nextAction: 'View receipt',
    );
    notifyListeners();
    return true;
  }

  bool reportProblem(String id, {required String reason}) {
    final details = reason.trim();
    if (!_isAt(id, OrderLifecycle.dispatched) || details.isEmpty) return false;
    _problemReason = details;
    _sharedOrder = _sharedOrder.copyWith(
      lifecycle: OrderLifecycle.problemReported,
      status: OrderStatus.exception,
      nextAction: 'View problem',
    );
    notifyListeners();
    return true;
  }

  bool _isAt(String id, OrderLifecycle lifecycle) =>
      id == _demoId && _sharedOrder.lifecycle == lifecycle;
}
