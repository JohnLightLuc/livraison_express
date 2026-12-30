import 'package:core/core.dart';
import 'package:equatable/equatable.dart';

import 'document_status.dart';
import 'driver_document.dart';
import 'driver_zone.dart';
import 'vehicle_kind.dart';

/// Compte livreur connecté.
final class Account extends Equatable {
  /// Crée un compte.
  const Account({
    required this.id,
    required this.phone,
    required this.status,
    this.firstName = '',
    this.lastName = '',
    this.zone,
    this.vehicle,
    this.blockReason,
    this.agencyCode,
    this.documents = const [],
  });

  /// Identifiant serveur.
  final String id;

  /// Numéro (10 chiffres).
  final String phone;

  /// Statut : en validation, actif ou bloqué.
  final AccountStatus status;

  /// Prénom (vide tant que le dossier n'est pas envoyé).
  final String firstName;

  /// Nom de famille (vide tant que le dossier n'est pas envoyé).
  final String lastName;

  /// Zone de travail.
  final DriverZone? zone;

  /// Véhicule.
  final VehicleKind? vehicle;

  /// Motif de blocage affiché au livreur.
  final String? blockReason;

  /// Code livreur, à donner pour recharger le crédit par appel (ex. `KY-4408`), connu du serveur.
  final String? agencyCode;

  /// Documents envoyés, avec leur état de vérification.
  final List<DriverDocument> documents;

  /// Documents refusés, à renvoyer.
  List<DriverDocument> get rejectedDocuments => [
    for (final document in documents)
      if (document.status == DocumentStatus.rejected) document,
  ];

  /// Vrai si le dossier d'inscription a été envoyé.
  bool get isProfileComplete => firstName.isNotEmpty && lastName.isNotEmpty;

  /// Initiales pour l'avatar.
  String get initials {
    final f = firstName.isEmpty ? '' : firstName[0];
    final l = lastName.isEmpty ? '' : lastName[0];
    return (f + l).toUpperCase();
  }

  /// Copie avec modifications.
  Account copyWith({AccountStatus? status}) => Account(
    id: id,
    phone: phone,
    status: status ?? this.status,
    firstName: firstName,
    lastName: lastName,
    zone: zone,
    vehicle: vehicle,
    blockReason: blockReason,
    agencyCode: agencyCode,
    documents: documents,
  );

  @override
  List<Object?> get props => [
    id,
    phone,
    status,
    firstName,
    lastName,
    zone,
    vehicle,
    blockReason,
    agencyCode,
    documents,
  ];
}
