/// Réponse à une demande de code.
final class OtpChallengeModel {
  /// Crée le modèle.
  const OtpChallengeModel({required this.phone, required this.resendAfter});

  /// Numéro destinataire.
  final String phone;

  /// Délai avant un nouvel envoi, en secondes.
  final int resendAfter;
}
