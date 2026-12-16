/// Statut d'un compte, partagé par les deux apps.
///
/// Le contrat API envoie un code ; un code inconnu est ignoré ([fromCode] renvoie `null`).
enum AccountStatus {
  /// Compte opérationnel.
  active('active'),

  /// Livreur dont les documents sont en cours de validation.
  pending('pending'),

  /// Compte bloqué par l'équipe Express.
  blocked('blocked');

  const AccountStatus(this.code);

  /// Code du contrat API.
  final String code;

  /// Statut correspondant à [code], ou `null` si inconnu.
  static AccountStatus? fromCode(String? code) {
    for (final s in values) {
      if (s.code == code) return s;
    }
    return null;
  }
}
