/// App-wide constants. No hard-coded magic strings in screens.
abstract final class AppConstants {
  static const defaultDeliverySlot = 'Today, 04 Nov · 12:00–14:00';
  static const etaUnavailable = 'ETA not available';

  static const String appName = 'Bershama';
  static const String tagline = 'Pharmaceutical Logistics & Distribution';

  // Currency / locale (Figma)
  static const String currencyCode = 'EGP';
  static const String currencySymbol = 'EGP';
  static const String locale = 'en_EG';
  static const String timeZone = 'Africa/Cairo'; // Cairo local (UTC+2)

  // Shared order used across the whole cross-role lifecycle (Figma board 07).
  static const String sharedOrderId = '#BS-261104-0842';
  static const int sharedOrderTotalEgp = 4050;
  static const int sharedOrderPacks = 45;
  static const int sharedOrderItems = 3;
  static const int sharedOrderCartons = 3;
  static const double sharedOrderWeightKg = 8.4;
  static const String sharedOrderCod = 'EGP 4,050';
  static const String sharedShipmentId = 'SH-1104-27';
  static const String sharedRouteId = 'CE-04';
  static const String sharedRouteName = 'Cairo East';
  static const String sharedVehicle = 'CAI-214';
  static const String sharedStaging = 'D-02';
  static const String sharedPoId = 'IN-261104-18';
  static const int sharedPoPacks = 900;
  static const String sharedOrderDate = '04 Nov 2026';

  /// Format minor-free EGP amount, e.g. `EGP 4,050.00`.
  static String formatEgp(num amount) {
    final s = amount.toStringAsFixed(2);
    final parts = s.split('.');
    final intPart = parts[0].replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
    return '$currencySymbol $intPart.${parts[1]}';
  }
}
