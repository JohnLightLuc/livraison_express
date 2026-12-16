/// Compte tel que renvoyé par l'API (ou son simulacre).
final class AccountModel {
  /// Crée un modèle de compte.
  const AccountModel({
    required this.id,
    required this.phone,
    required this.statusCode,
    this.firstName = '',
    this.lastName = '',
    this.zoneCode,
    this.vehicleCode,
    this.blockReason,
  });

  /// Identifiant.
  final String id;

  /// Numéro (10 chiffres).
  final String phone;

  /// Code du statut (`active`, `pending`, `blocked`).
  final String statusCode;

  /// Prénom.
  final String firstName;

  /// Nom de famille.
  final String lastName;

  /// Code de la zone de travail.
  final String? zoneCode;

  /// Code du véhicule.
  final String? vehicleCode;

  /// Motif de blocage.
  final String? blockReason;

  /// Copie avec modifications.
  AccountModel copyWith({
    String? statusCode,
    String? firstName,
    String? lastName,
    String? zoneCode,
    String? vehicleCode,
  }) => AccountModel(
    id: id,
    phone: phone,
    statusCode: statusCode ?? this.statusCode,
    firstName: firstName ?? this.firstName,
    lastName: lastName ?? this.lastName,
    zoneCode: zoneCode ?? this.zoneCode,
    vehicleCode: vehicleCode ?? this.vehicleCode,
    blockReason: blockReason,
  );
}
