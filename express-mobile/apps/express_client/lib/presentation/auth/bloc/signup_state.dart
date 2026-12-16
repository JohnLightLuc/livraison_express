import 'package:core/core.dart';
import 'package:equatable/equatable.dart';

import '../../../domain/entities/auth/profile_form_error.dart';
import 'signup_status.dart';

/// État du formulaire d'inscription du client.
final class SignupState extends Equatable {
  /// Crée un état.
  const SignupState({
    this.status = SignupStatus.initial,
    this.firstName = '',
    this.lastName = '',
    this.errors = const {},
    this.failure,
  });

  /// Phase courante.
  final SignupStatus status;

  /// Prénom saisi.
  final String firstName;

  /// Nom de famille saisi.
  final String lastName;

  /// Erreurs de saisie, affichées après une tentative.
  final Set<ProfileFormError> errors;

  /// Échec de l'enregistrement.
  final Failure? failure;

  /// Enregistrement en cours.
  bool get isBusy => status == SignupStatus.saving;

  /// Copie ; [failure] retombe à `null` sauf s'il est fourni.
  SignupState copyWith({
    SignupStatus? status,
    String? firstName,
    String? lastName,
    Set<ProfileFormError>? errors,
    Failure? failure,
  }) => SignupState(
    status: status ?? this.status,
    firstName: firstName ?? this.firstName,
    lastName: lastName ?? this.lastName,
    errors: errors ?? this.errors,
    failure: failure,
  );

  @override
  List<Object?> get props => [status, firstName, lastName, errors, failure];
}
