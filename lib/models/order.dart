import 'order_status.dart';

/// Order model (T4). Mock data only; no backend.
class Order {
  const Order({
    required this.id,
    required this.status,
    this.totalEgp = 0,
    this.itemCount = 0,
    this.packCount = 0,
    this.cartons = 0,
    this.weightKg = 0,
    this.cod = false,
    this.createdAtLabel = '',
    this.nextAction = '',
    this.recipientName = '',
    this.pharmacyName = '',
    this.lifecycle = OrderLifecycle.submitted,
  });

  final String id;
  final OrderStatus status;
  final num totalEgp;
  final int itemCount;
  final int packCount;
  final int cartons;
  final double weightKg;
  final bool cod;
  final String createdAtLabel;
  final String nextAction;
  final String recipientName;
  final String pharmacyName;
  final OrderLifecycle lifecycle;

  Order copyWith({
    String? id,
    OrderStatus? status,
    num? totalEgp,
    int? itemCount,
    int? packCount,
    int? cartons,
    double? weightKg,
    bool? cod,
    String? createdAtLabel,
    String? nextAction,
    String? recipientName,
    String? pharmacyName,
    OrderLifecycle? lifecycle,
  }) {
    return Order(
      id: id ?? this.id,
      status: status ?? this.status,
      totalEgp: totalEgp ?? this.totalEgp,
      itemCount: itemCount ?? this.itemCount,
      packCount: packCount ?? this.packCount,
      cartons: cartons ?? this.cartons,
      weightKg: weightKg ?? this.weightKg,
      cod: cod ?? this.cod,
      createdAtLabel: createdAtLabel ?? this.createdAtLabel,
      nextAction: nextAction ?? this.nextAction,
      recipientName: recipientName ?? this.recipientName,
      pharmacyName: pharmacyName ?? this.pharmacyName,
      lifecycle: lifecycle ?? this.lifecycle,
    );
  }
}

/// Medicine order line.
class OrderItem {
  const OrderItem({
    required this.medicineName,
    required this.packs,
    this.dosage = '',
  });
  final String medicineName;
  final int packs;
  final String dosage;
}
