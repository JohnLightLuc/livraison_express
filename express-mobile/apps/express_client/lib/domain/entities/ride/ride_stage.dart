/// Étape d'une course en cours.
enum RideStage {
  /// Le livreur rejoint le lieu de retrait.
  toPickup('to_pickup'),

  /// Colis récupéré.
  pickedUp('picked_up'),

  /// En route vers la destination.
  delivering('delivering'),

  /// Livré.
  delivered('delivered');

  const RideStage(this.code);

  /// Code du contrat API.
  final String code;

  /// Étape correspondant à [code], ou `null` si inconnue.
  static RideStage? fromCode(String? code) {
    for (final s in values) {
      if (s.code == code) return s;
    }
    return null;
  }
}
