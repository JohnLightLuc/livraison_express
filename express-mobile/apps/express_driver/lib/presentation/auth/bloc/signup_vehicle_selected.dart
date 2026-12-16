part of 'signup_event.dart';

/// Le véhicule a changé.
final class SignupVehicleSelected extends SignupEvent {
  /// Crée l'événement.
  const SignupVehicleSelected(this.value);

  /// Valeur choisie.
  final VehicleKind value;

  @override
  List<Object?> get props => [value];
}
