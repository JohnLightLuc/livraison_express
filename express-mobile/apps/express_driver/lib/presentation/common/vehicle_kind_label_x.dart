import 'package:design_system/design_system.dart';

import '../../domain/entities/auth/vehicle_kind.dart';
import '../../l10n/generated/app_localizations.dart';

/// Libellé et illustration d'un [VehicleKind].
extension VehicleKindLabelX on VehicleKind {
  /// Nom du véhicule dans la langue de l'app.
  String label(AppLocalizations l10n) => switch (this) {
    VehicleKind.moto => l10n.vehicleMoto,
    VehicleKind.tricycle => l10n.vehicleTricycle,
    VehicleKind.car => l10n.vehicleCar,
  };

  /// Illustration du design system.
  AppVehicleKind get illustration => switch (this) {
    VehicleKind.moto => AppVehicleKind.moto,
    VehicleKind.tricycle => AppVehicleKind.tricycle,
    VehicleKind.car => AppVehicleKind.car,
  };
}
