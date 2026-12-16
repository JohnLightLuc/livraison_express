/// Véhicule d'un livreur.
enum RideVehicle {
  /// Moto ou scooter.
  moto('moto'),

  /// Tricycle.
  tricycle('tricycle'),

  /// Voiture.
  car('car');

  const RideVehicle(this.code);

  /// Code du contrat API.
  final String code;

  /// Véhicule correspondant à [code], ou `null` si inconnu.
  static RideVehicle? fromCode(String? code) {
    for (final v in values) {
      if (v.code == code) return v;
    }
    return null;
  }
}
