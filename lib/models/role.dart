/// Four workspaces (screen 03). Phase 1 §1.2.
enum Role {
  pharmacyManager('Pharmacy Manager', 'Pharmacy'),
  warehouseAdmin('Warehouse or Hub Administrator', 'Warehouse'),
  dispatcher('Logistics Dispatcher', 'Dispatcher'),
  driver('Delivery Driver', 'Driver');

  const Role(this.title, this.shortLabel);
  final String title;
  final String shortLabel;
}
