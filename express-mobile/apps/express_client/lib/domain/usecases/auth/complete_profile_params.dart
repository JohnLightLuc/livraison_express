import 'package:equatable/equatable.dart';

/// Paramètres de complétion du profil.
final class CompleteProfileParams extends Equatable {
  /// Crée les paramètres.
  const CompleteProfileParams({
    required this.firstName,
    required this.lastName,
  });

  /// Prénom.
  final String firstName;

  /// Nom de famille.
  final String lastName;

  @override
  List<Object?> get props => [firstName, lastName];
}
