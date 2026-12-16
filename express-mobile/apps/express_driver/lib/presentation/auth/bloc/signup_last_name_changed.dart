part of 'signup_event.dart';

/// Le nom de famille a changé.
final class SignupLastNameChanged extends SignupEvent {
  /// Crée l'événement.
  const SignupLastNameChanged(this.value);

  /// Nouvelle valeur.
  final String value;

  @override
  List<Object?> get props => [value];
}
