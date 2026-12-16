import 'package:core/core.dart';
import 'package:equatable/equatable.dart';

/// Compte connecté.
final class Account extends Equatable {
  /// Crée un compte.
  const Account({
    required this.id,
    required this.phone,
    required this.status,
    this.firstName = '',
    this.lastName = '',
    this.blockReason,
  });

  /// Identifiant serveur.
  final String id;

  /// Numéro (10 chiffres).
  final String phone;

  /// Statut du compte.
  final AccountStatus status;

  /// Prénom (vide tant que le profil n'est pas complété).
  final String firstName;

  /// Nom de famille (vide tant que le profil n'est pas complété).
  final String lastName;

  /// Motif de blocage affiché à l'utilisateur, si [status] est bloqué.
  final String? blockReason;

  /// Vrai si le prénom et le nom sont renseignés.
  bool get isProfileComplete => firstName.isNotEmpty && lastName.isNotEmpty;

  /// Initiales pour l'avatar.
  String get initials {
    final f = firstName.isEmpty ? '' : firstName[0];
    final l = lastName.isEmpty ? '' : lastName[0];
    return (f + l).toUpperCase();
  }

  /// Copie avec modifications.
  Account copyWith({
    String? firstName,
    String? lastName,
    AccountStatus? status,
  }) => Account(
    id: id,
    phone: phone,
    status: status ?? this.status,
    firstName: firstName ?? this.firstName,
    lastName: lastName ?? this.lastName,
    blockReason: blockReason,
  );

  @override
  List<Object?> get props => [
    id,
    phone,
    status,
    firstName,
    lastName,
    blockReason,
  ];
}
