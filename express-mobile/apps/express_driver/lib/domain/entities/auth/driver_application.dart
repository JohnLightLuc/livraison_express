import 'package:equatable/equatable.dart';

import 'document_kind.dart';
import 'driver_zone.dart';
import 'vehicle_kind.dart';

/// Dossier d'inscription d'un livreur.
final class DriverApplication extends Equatable {
  /// Crée un dossier.
  const DriverApplication({
    required this.firstName,
    required this.lastName,
    required this.zone,
    required this.vehicle,
    required this.documents,
  });

  /// Prénom.
  final String firstName;

  /// Nom de famille.
  final String lastName;

  /// Zone de travail.
  final DriverZone zone;

  /// Véhicule.
  final VehicleKind vehicle;

  /// Photos des documents fournis (chemin du fichier local par document).
  final Map<DocumentKind, String> documents;

  @override
  List<Object?> get props => [firstName, lastName, zone, vehicle, documents];
}
