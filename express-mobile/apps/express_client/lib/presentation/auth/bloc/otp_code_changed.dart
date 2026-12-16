part of 'otp_event.dart';

/// Le code saisi a changé.
final class OtpCodeChanged extends OtpEvent {
  /// Crée l'événement.
  const OtpCodeChanged(this.value);

  /// Texte saisi (chiffres).
  final String value;

  @override
  List<Object?> get props => [value];
}
