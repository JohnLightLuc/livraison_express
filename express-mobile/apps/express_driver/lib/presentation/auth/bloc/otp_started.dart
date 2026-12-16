part of 'otp_event.dart';

/// L'écran du code s'ouvre : démarre le compte à rebours.
final class OtpStarted extends OtpEvent {
  /// Crée l'événement.
  const OtpStarted({required this.phone, required this.resendSeconds});

  /// Numéro destinataire.
  final String phone;

  /// Délai avant un nouvel envoi.
  final int resendSeconds;

  @override
  List<Object?> get props => [phone, resendSeconds];
}
