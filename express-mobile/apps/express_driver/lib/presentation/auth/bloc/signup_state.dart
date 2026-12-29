import 'package:core/core.dart';
import 'package:equatable/equatable.dart';

import '../../../domain/entities/auth/application_form_error.dart';
import '../../../domain/entities/auth/document_kind.dart';
import '../../../domain/entities/auth/driver_zone.dart';
import '../../../domain/entities/auth/vehicle_kind.dart';
import 'signup_status.dart';
import 'signup_step.dart';

/// État du formulaire d'inscription du livreur.
final class SignupState extends Equatable {
  /// Crée un état.
  const SignupState({
    this.step = SignupStep.identity,
    this.status = SignupStatus.initial,
    this.firstName = '',
    this.lastName = '',
    this.zone = DriverZone.cocody,
    this.vehicle = VehicleKind.moto,
    this.documents = const {},
    this.expiries = const {},
    this.errors = const {},
    this.failure,
  });

  /// Étape affichée.
  final SignupStep step;

  /// Phase courante.
  final SignupStatus status;

  /// Prénom saisi.
  final String firstName;

  /// Nom de famille saisi.
  final String lastName;

  /// Zone de travail choisie.
  final DriverZone zone;

  /// Véhicule choisi.
  final VehicleKind vehicle;

  /// Photos ajoutées (chemin local par document).
  final Map<DocumentKind, String> documents;

  /// Dates d'expiration saisies (permis, assurance).
  final Map<DocumentKind, DateTime> expiries;

  /// Erreurs de saisie, affichées après une tentative.
  final Set<ApplicationFormError> errors;

  /// Échec de l'envoi.
  final Failure? failure;

  /// Envoi en cours.
  bool get isBusy => status == SignupStatus.saving;

  /// Copie ; [failure] retombe à `null` sauf s'il est fourni.
  SignupState copyWith({
    SignupStep? step,
    SignupStatus? status,
    String? firstName,
    String? lastName,
    DriverZone? zone,
    VehicleKind? vehicle,
    Map<DocumentKind, String>? documents,
    Map<DocumentKind, DateTime>? expiries,
    Set<ApplicationFormError>? errors,
    Failure? failure,
  }) => SignupState(
    step: step ?? this.step,
    status: status ?? this.status,
    firstName: firstName ?? this.firstName,
    lastName: lastName ?? this.lastName,
    zone: zone ?? this.zone,
    vehicle: vehicle ?? this.vehicle,
    documents: documents ?? this.documents,
    expiries: expiries ?? this.expiries,
    errors: errors ?? this.errors,
    failure: failure,
  );

  @override
  List<Object?> get props => [
    step,
    status,
    firstName,
    lastName,
    zone,
    vehicle,
    documents,
    expiries,
    errors,
    failure,
  ];
}
