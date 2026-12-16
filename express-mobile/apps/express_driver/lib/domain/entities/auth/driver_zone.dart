/// Zones de travail proposées à l'inscription.
enum DriverZone {
  /// Cocody.
  cocody('cocody'),

  /// Plateau.
  plateau('plateau'),

  /// Marcory.
  marcory('marcory'),

  /// Yopougon.
  yopougon('yopougon'),

  /// Abobo.
  abobo('abobo');

  const DriverZone(this.code);

  /// Code du contrat API.
  final String code;

  /// Zone correspondant à [code], ou `null` si inconnue.
  static DriverZone? fromCode(String? code) {
    for (final z in values) {
      if (z.code == code) return z;
    }
    return null;
  }
}
