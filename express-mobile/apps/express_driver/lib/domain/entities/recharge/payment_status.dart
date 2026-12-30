/// État d'une recharge payée dans l'application.
enum PaymentStatus {
  /// En attente de l'opérateur.
  pending('pending'),

  /// Argent reçu, crédit ajouté.
  succeeded('succeeded'),

  /// Refusé, abandonné ou expiré.
  failed('failed');

  const PaymentStatus(this.code);

  /// Code du serveur.
  final String code;

  /// État correspondant à [code] ; `null` s'il est inconnu.
  static PaymentStatus? fromCode(String? code) {
    for (final status in values) {
      if (status.code == code) return status;
    }
    return null;
  }
}
