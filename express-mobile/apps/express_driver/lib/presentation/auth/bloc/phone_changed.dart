part of 'phone_event.dart';

/// Le texte du champ numéro a changé.
final class PhoneChanged extends PhoneEvent {
  /// Crée l'événement.
  const PhoneChanged(this.value);

  /// Texte saisi (chiffres et séparateurs).
  final String value;

  @override
  List<Object?> get props => [value];
}
