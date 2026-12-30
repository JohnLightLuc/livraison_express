/// Coordonnées d'Express renvoyées par `GET client/config` (clé `support`).
class SupportContactsModel {
  /// Crée le modèle.
  const SupportContactsModel({
    this.phone,
    this.whatsapp,
    this.email,
    this.hours,
  });

  /// Lit la réponse complète de `client/config` ; un champ vide vaut `null`.
  factory SupportContactsModel.fromConfigJson(Map<String, dynamic> json) {
    final support = json['support'] as Map<String, dynamic>? ?? const {};
    String? filled(Object? value) =>
        value is String && value.trim().isNotEmpty ? value.trim() : null;
    return SupportContactsModel(
      phone: filled(support['phone']),
      whatsapp: filled(support['whatsapp']),
      email: filled(support['email']),
      hours: filled(support['hours']),
    );
  }

  /// Numéro à appeler.
  final String? phone;

  /// Numéro WhatsApp.
  final String? whatsapp;

  /// Adresse de courriel.
  final String? email;

  /// Horaires.
  final String? hours;
}
