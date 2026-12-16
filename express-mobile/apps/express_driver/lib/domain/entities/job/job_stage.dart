/// Étape d'une course acceptée, côté livreur.
enum JobStage {
  /// Le livreur rejoint le lieu de retrait.
  toPickup('to_pickup'),

  /// Colis récupéré : le livreur rejoint la destination.
  toDropoff('to_dropoff'),

  /// Livraison confirmée.
  delivered('delivered');

  const JobStage(this.code);

  /// Code du contrat API.
  final String code;

  /// Étape correspondant à [code], ou `null` si inconnue.
  static JobStage? fromCode(String? code) {
    for (final s in values) {
      if (s.code == code) return s;
    }
    return null;
  }
}
