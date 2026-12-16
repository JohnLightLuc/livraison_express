/// Véhicules acceptés pour livrer.
enum VehicleKind {
  /// Moto ou scooter.
  moto('moto'),

  /// Tricycle.
  tricycle('tricycle'),

  /// Voiture.
  car('car');

  const VehicleKind(this.code);

  /// Code du contrat API.
  final String code;

  /// Véhicules proposés à l'inscription pour l'instant (la moto seulement).
  static const List<VehicleKind> offered = [moto];

  /// Véhicule correspondant à [code], ou `null` si inconnu.
  static VehicleKind? fromCode(String? code) {
    for (final v in values) {
      if (v.code == code) return v;
    }
    return null;
  }
}
