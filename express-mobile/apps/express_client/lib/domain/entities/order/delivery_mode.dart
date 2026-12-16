/// Modes de livraison : plus c'est rapide, plus c'est cher.
enum DeliveryMode {
  /// Livraison urgente : prix majoré.
  urgent('urgent', 1.3, 30),

  /// Livraison standard : prix de référence.
  standard('standard', 1, 60),

  /// Livraison économique : prix réduit, délai plus long.
  economy('economy', 0.8, 120);

  const DeliveryMode(this.code, this.priceFactor, this.etaMinutes);

  /// Code du contrat API.
  final String code;

  /// Coefficient appliqué au prix standard.
  final double priceFactor;

  /// Délai annoncé, en minutes.
  final int etaMinutes;

  /// Écart de prix en pourcentage par rapport au standard (+30, 0, -20).
  int get percentDelta => ((priceFactor - 1) * 100).round();

  /// Mode correspondant à [code], ou `null` si inconnu.
  static DeliveryMode? fromCode(String? code) {
    for (final m in values) {
      if (m.code == code) return m;
    }
    return null;
  }
}
