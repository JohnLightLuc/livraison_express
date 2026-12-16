part of 'signup_event.dart';

/// Le prénom a changé.
final class SignupFirstNameChanged extends SignupEvent {
  /// Crée l'événement.
  const SignupFirstNameChanged(this.value);

  /// Nouvelle valeur.
  final String value;

  @override
  List<Object?> get props => [value];
}
