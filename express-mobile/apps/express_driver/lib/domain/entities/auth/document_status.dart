/// Avancement de la vérification d'un document.
enum DocumentStatus {
  /// Envoyé, pas encore vérifié.
  pending('pending'),

  /// Validé par Express.
  approved('approved'),

  /// Refusé : à renvoyer.
  rejected('rejected');

  const DocumentStatus(this.code);

  /// Code du contrat API.
  final String code;

  /// Statut correspondant à [code], `null` s'il est inconnu.
  static DocumentStatus? fromCode(String? code) {
    for (final status in values) {
      if (status.code == code) return status;
    }
    return null;
  }
}
