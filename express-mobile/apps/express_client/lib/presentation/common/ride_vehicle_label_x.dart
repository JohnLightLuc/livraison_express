import 'package:design_system/design_system.dart';

import '../../domain/entities/ride/ride_vehicle.dart';
import '../../l10n/generated/app_localizations.dart';

/// Libellé et illustration d'un [RideVehicle].
extension RideVehicleLabelX on RideVehicle {
  /// Nom du véhicule.
  String label(AppLocalizations l10n) => switch (this) {
    RideVehicle.moto => l10n.vehicleMoto,
    RideVehicle.tricycle => l10n.vehicleTricycle,
    RideVehicle.car => l10n.vehicleCar,
  };

  /// Illustration du design system.
  AppVehicleKind get illustration => switch (this) {
    RideVehicle.moto => AppVehicleKind.moto,
    RideVehicle.tricycle => AppVehicleKind.tricycle,
    RideVehicle.car => AppVehicleKind.car,
  };
}
