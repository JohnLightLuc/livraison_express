/// Compte tel que renvoyé par l'API (ou son simulacre).
final class AccountModel {
  /// Crée un modèle de compte.
  const AccountModel({
    required this.id,
    required this.phone,
    required this.statusCode,
    this.firstName = '',
    this.lastName = '',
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

  /// Motif de blocage.
  final String? blockReason;

  /// Copie avec modifications.
  AccountModel copyWith({String? firstName, String? lastName}) => AccountModel(
    id: id,
    phone: phone,
    statusCode: statusCode,
    firstName: firstName ?? this.firstName,
    lastName: lastName ?? this.lastName,
    blockReason: blockReason,
  );
}
