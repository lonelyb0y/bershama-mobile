import 'package:bershama_mobile/core/constants/app_constants.dart';
import 'package:bershama_mobile/data/mock/mock_orders.dart';
import 'package:bershama_mobile/data/repositories/order_repository.dart';
import 'package:bershama_mobile/models/demo_vehicle_capacity.dart';
import 'package:bershama_mobile/models/order_status.dart';
import 'package:flutter_test/flutter_test.dart';

const id = AppConstants.sharedOrderId;
const manifest = {'PND-500-24': 20, 'AUG-1G-14': 10, 'GLU-500-50': 15};

void main() {
  late OrderRepository repo;
  late int changes;
  setUp(() {
    repo = OrderRepository();
    changes = 0;
    repo.addListener(() => changes++);
  });
  tearDown(() => repo.dispose());

  bool pack({Map<String, int> counts = manifest, bool seals = true}) =>
      repo.completePacking(id, verifiedPacks: counts, sealsVerified: seals);

  bool assign({
    String driver = 'Ahmed Hassan',
    String vehicle = 'CAI-214',
    String route = 'CE-04',
  }) => repo.assign(id, driverId: driver, vehicleId: vehicle, routeId: route);

  bool confirm({
    String recipient = 'Dr. Mariam Adel',
    bool seals = true,
    bool signature = true,
    num cash = 4050,
  }) => repo.confirmDelivery(
    id,
    recipient: recipient,
    sealsVerified: seals,
    signatureConfirmed: signature,
    cashCollectedEgp: cash,
  );

  test(
    'checkout replaces only the untouched demo row with valid stock',
    () async {
      expect(repo.linePacks, manifest);
      expect(() => repo.linePacks.clear(), throwsUnsupportedError);
      expect(() => repo.orders.clear(), throwsUnsupportedError);
      expect(repo.byId('missing'), isNull);
      for (final invalid in [
        <String, int>{},
        {'UNKNOWN': 2},
        {'PND-500-24': 0},
        {'PND-500-24': -1},
        {'AUG-1G-14': 421},
      ]) {
        expect(repo.placeDemoOrder(invalid, deliverySlot: 'Today'), isNull);
      }
      expect(repo.placeDemoOrder(manifest, deliverySlot: ' '), isNull);
      expect(changes, 0);
      final cart = {' PND-500-24 ': 2, 'GLU-500-50': 1};
      final placed = repo.placeDemoOrder(cart, deliverySlot: ' Today · 12:00 ');
      expect(placed!.id, id);
      expect(placed.packCount, 3);
      expect(placed.itemCount, 2);
      expect(placed.totalEgp, 204);
      expect(placed.cartons, 1);
      expect(placed.weightKg, closeTo(0.56, 0.0001));
      expect(repo.deliverySlot, 'Today · 12:00');
      cart.clear();
      expect(repo.linePacks, {'PND-500-24': 2, 'GLU-500-50': 1});
      expect(await repo.fetchById(id), same(placed));
      expect(await repo.fetchSharedOrder(), same(placed));
      expect(await repo.fetchAll(), [placed, ...mockOrders.skip(1)]);
      expect(repo.placeDemoOrder(manifest, deliverySlot: 'Tomorrow'), isNull);
      expect(pack(), isFalse);
      expect(pack(counts: const {'GLU-500-50': 1, 'PND-500-24': 2}), isTrue);
      expect(repo.enqueue(id), isTrue);
      expect(assign(), isTrue);
      expect(repo.releaseRoute(id), isTrue);
      expect(confirm(cash: 4050), isFalse);
      expect(repo.proof, isNull);
      expect(changes, 5);
      expect(confirm(cash: 204), isTrue);
      final delivered = await repo.fetchSharedOrder();
      expect(delivered!.id, id);
      expect(delivered.totalEgp, 204);
      expect(delivered.status, OrderStatus.delivered);
      expect(delivered.lifecycle, OrderLifecycle.delivered);
      expect(repo.proof?.cashCollectedEgp, 204);
      expect(changes, 6);
    },
  );

  test('placing the Figma cart preserves its shipment dimensions', () {
    final order = repo.placeDemoOrder(manifest, deliverySlot: 'Today')!;
    expect(order.cartons, 3);
    expect(order.weightKg, 8.4);
  });

  test('checkout rejects stock-valid cargo that fits neither demo van', () {
    final original = repo.byId(id);
    // 901 packs of a medicine with 1,280 in stock need 61 cartons.
    expect(
      repo.placeDemoOrder({'PND-500-24': 901}, deliverySlot: 'Tomorrow'),
      isNull,
    );
    expect(repo.byId(id), same(original));
    expect(repo.linePacks, manifest);
    expect(repo.deliverySlot, 'Today, 04 Nov · 12:00–14:00');
    expect(changes, 0);
    expect(repo.placeDemoOrder(manifest, deliverySlot: 'Today'), isNotNull);
  });

  test('checkout accepts a load that fits only the alternate van', () {
    const largeCart = {'PND-500-24': 661}; // 45 cartons; CAI-214 has 44 free.
    final placed = repo.placeDemoOrder(largeCart, deliverySlot: 'Tomorrow');
    expect(placed?.cartons, 45);
    expect(pack(counts: largeCart), isTrue);
    expect(repo.enqueue(id), isTrue);
    expect(assign(), isFalse);
    expect(repo.assignment, isNull);
    expect(repo.byId(id)?.lifecycle, OrderLifecycle.prepared);
    expect(changes, 3);
    expect(assign(vehicle: 'CAI-306'), isTrue);
    expect(repo.assignment?.vehicleId, 'CAI-306');
  });

  test('assignment accepts cargo at the default van carton limit', () {
    const cart = {'PND-500-24': 660}; // 44 new + 16 already loaded.
    expect(repo.placeDemoOrder(cart, deliverySlot: 'Today')?.cartons, 44);
    expect(pack(counts: cart), isTrue);
    expect(repo.enqueue(id), isTrue);
    expect(assign(), isTrue);
  });

  test('demo vehicle fit checks free payload even when cartons fit', () {
    final standard = demoVehicleCapacities['CAI-214']!;
    final alternate = demoVehicleCapacities['CAI-306']!;
    expect(standard.fits((cartons: 44, weightKg: 440)), isTrue);
    expect(standard.fits((cartons: 44, weightKg: 440.1)), isFalse);
    expect(alternate.fits((cartons: 60, weightKg: 320)), isTrue);
    expect(alternate.fits((cartons: 60, weightKg: 320.1)), isFalse);
  });

  test(
    'packing, queue, assignment and release lead to a single valid proof',
    () async {
      expect(repo.enqueue(id), isFalse);
      expect(assign(), isFalse);
      expect(repo.releaseRoute(id), isFalse);
      expect(confirm(), isFalse);
      expect(repo.reportProblem(id, reason: 'Not delivered'), isFalse);
      expect(pack(seals: false), isFalse);
      expect(pack(counts: const {'PND-500-24': 45}), isFalse);
      expect(
        repo.completePacking(
          mockOrders[1].id,
          verifiedPacks: manifest,
          sealsVerified: true,
        ),
        isFalse,
      );
      expect(changes, 0);
      expect(pack(), isTrue);
      expect(repo.byId(id)!.lifecycle, OrderLifecycle.prepared);
      expect(repo.byId(id)!.status, OrderStatus.picking);
      expect(pack(), isFalse);
      expect(repo.placeDemoOrder(manifest, deliverySlot: 'Today'), isNull);
      expect(assign(), isFalse);
      expect(repo.enqueue(id), isTrue);
      expect(repo.queued, isTrue);
      expect(repo.enqueue(id), isFalse);
      expect(assign(driver: 'Unavailable'), isFalse);
      expect(assign(vehicle: 'CAI-999'), isFalse);
      expect(assign(route: 'CE-99'), isFalse);
      expect(repo.releaseRoute(id), isFalse);
      expect(assign(), isTrue);
      expect(repo.assignment, (
        driverId: 'Ahmed Hassan',
        vehicleId: 'CAI-214',
        routeId: 'CE-04',
      ));
      expect(assign(vehicle: 'CAI-306'), isFalse);
      expect(repo.releaseRoute(id), isTrue);
      expect(repo.byId(id)!.lifecycle, OrderLifecycle.dispatched);
      expect(repo.byId(id)!.status, OrderStatus.inTransit);
      expect(repo.releaseRoute(id), isFalse);
      expect(confirm(recipient: ' '), isFalse);
      expect(confirm(cash: 4000), isFalse);
      expect(confirm(cash: double.nan), isFalse);
      expect(confirm(seals: false), isFalse);
      expect(confirm(signature: false), isFalse);
      expect(changes, 4);
      expect(repo.proof, isNull);
      expect(confirm(recipient: '  Demo recipient  '), isTrue);
      expect(repo.proof, (recipient: 'Demo recipient', cashCollectedEgp: 4050));
      expect(
        (await repo.fetchSharedOrder())!.lifecycle,
        OrderLifecycle.delivered,
      );
      expect((await repo.fetchAll()).first.status, OrderStatus.delivered);
      expect(confirm(), isFalse);
      expect(repo.reportProblem(id, reason: 'Already delivered'), isFalse);
      expect(repo.problemReason, isNull);
      expect(changes, 5);
    },
  );

  test('problem is a terminal alternative to proof', () {
    expect(pack(), isTrue);
    expect(repo.enqueue(id), isTrue);
    expect(assign(vehicle: 'CAI-306'), isTrue);
    expect(repo.releaseRoute(id), isTrue);
    expect(repo.reportProblem(id, reason: '  '), isFalse);
    expect(repo.reportProblem(id, reason: '  Outlet closed  '), isTrue);
    expect(repo.byId(id)!.status, OrderStatus.exception);
    expect(repo.byId(id)!.lifecycle, OrderLifecycle.problemReported);
    expect(repo.problemReason, 'Outlet closed');
    expect(repo.reportProblem(id, reason: 'Second attempt'), isFalse);
    expect(confirm(), isFalse);
    expect(repo.proof, isNull);
    expect(changes, 5);
  });
}
