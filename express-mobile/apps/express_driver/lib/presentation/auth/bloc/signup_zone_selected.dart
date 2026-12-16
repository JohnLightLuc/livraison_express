part of 'signup_event.dart';

/// La zone de travail a changé.
final class SignupZoneSelected extends SignupEvent {
  /// Crée l'événement.
  const SignupZoneSelected(this.value);

  /// Valeur choisie.
  final DriverZone value;

  @override
  List<Object?> get props => [value];
}
