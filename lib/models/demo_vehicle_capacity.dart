import '../core/constants/app_constants.dart';

typedef DemoCargo = ({int cartons, double weightKg});

/// Estimates whole cartons and weight from the seed's per-pack ratios.
/// The demo has no medicine-specific dimensions or weights.
DemoCargo estimateDemoCargo(int packs) {
  const packsPerCarton =
      AppConstants.sharedOrderPacks ~/ AppConstants.sharedOrderCartons;
  return (
    cartons: (packs + packsPerCarton - 1) ~/ packsPerCarton,
    weightKg:
        AppConstants.sharedOrderWeightKg *
        (packs / AppConstants.sharedOrderPacks),
  );
}

/// Capacity available for the shared shipment in one demo vehicle.
class DemoVehicleCapacity {
  const DemoVehicleCapacity.free({
    required this.freeCartons,
    required this.freeKg,
  }) : loadedCartons = 0,
       loadedKg = 0;

  const DemoVehicleCapacity.total({
    required int cartons,
    required int kg,
    required this.loadedCartons,
    required this.loadedKg,
  }) : freeCartons = cartons - loadedCartons,
       freeKg = kg - loadedKg;

  final int freeCartons;
  final int freeKg;
  final int loadedCartons;
  final int loadedKg;

  int get cartonLimit => freeCartons + loadedCartons;
  int get payloadLimitKg => freeKg + loadedKg;

  bool fits(DemoCargo cargo) =>
      cargo.cartons <= freeCartons && cargo.weightKg <= freeKg;
}

const demoVehicleCapacities = {
  AppConstants.sharedVehicle: DemoVehicleCapacity.total(
    cartons: 60,
    kg: 500,
    loadedCartons: 16,
    loadedKg: 60,
  ),
  // Figma specifies only free payload for CAI-306. Cap the demo at 60 free
  // cartons as well; no total capacity or existing cargo is shown for it.
  'CAI-306': DemoVehicleCapacity.free(freeCartons: 60, freeKg: 320),
};

bool demoFleetFits(DemoCargo cargo) =>
    demoVehicleCapacities.values.any((vehicle) => vehicle.fits(cargo));
