/// Réglages publics du serveur (`GET driver/config`).
class DriverConfigModel {
  /// Crée le modèle.
  const DriverConfigModel({
    this.phone,
    this.whatsapp,
    this.email,
    this.hours,
    this.depositNumbers = const [],
    this.online,
  });

  /// Lit la réponse du serveur ; un serveur plus ancien n'envoie pas `recharge`.
  factory DriverConfigModel.fromJson(Map<String, dynamic> json) {
    final support = json['support'] as Map<String, dynamic>? ?? const {};
    final recharge = json['recharge'] as Map<String, dynamic>? ?? const {};
    final online = recharge['online'] as Map<String, dynamic>?;
    final numbers = recharge['deposit_numbers'] as List<dynamic>? ?? const [];
    return DriverConfigModel(
      phone: _filled(support['phone']),
      whatsapp: _filled(support['whatsapp']),
      email: _filled(support['email']),
      hours: _filled(support['hours']),
      depositNumbers: [
        for (final n in numbers.cast<Map<String, dynamic>>())
          (label: n['label'] as String, number: n['number'] as String),
      ],
      online: online == null
          ? null
          : (
              min: (online['min'] as num).toInt(),
              max: (online['max'] as num).toInt(),
              methods: [
                for (final m
                    in (online['methods'] as List<dynamic>)
                        .cast<Map<String, dynamic>>())
                  (id: m['value'] as String, label: m['label'] as String),
              ],
            ),
    );
  }

  /// Numéro à appeler, au format international.
  final String? phone;

  /// Numéro WhatsApp, sans « + » ni espaces.
  final String? whatsapp;

  /// Adresse de courriel.
  final String? email;

  /// Horaires.
  final String? hours;

  /// Numéros Mobile Money d'Express.
  final List<({String label, String number})> depositNumbers;

  /// Paiement en ligne ; `null` s'il est désactivé.
  final ({int min, int max, List<({String id, String label})> methods})? online;

  static String? _filled(Object? value) =>
      value is String && value.trim().isNotEmpty ? value.trim() : null;
}
