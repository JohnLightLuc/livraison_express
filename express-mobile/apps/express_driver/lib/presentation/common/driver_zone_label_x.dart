import '../../domain/entities/auth/driver_zone.dart';
import '../../l10n/generated/app_localizations.dart';

/// Libellé localisé d'une [DriverZone].
extension DriverZoneLabelX on DriverZone {
  /// Nom de la zone dans la langue de l'app.
  String label(AppLocalizations l10n) => switch (this) {
    DriverZone.cocody => l10n.zoneCocody,
    DriverZone.plateau => l10n.zonePlateau,
    DriverZone.marcory => l10n.zoneMarcory,
    DriverZone.yopougon => l10n.zoneYopougon,
    DriverZone.abobo => l10n.zoneAbobo,
  };
}
