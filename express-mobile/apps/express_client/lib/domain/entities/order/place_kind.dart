/// Catégorie d'un lieu, pour choisir son icône dans les résultats de recherche.
enum PlaceKind {
  /// Lieu quelconque.
  place('place'),

  /// Commerce, marché, centre commercial.
  shop('shop'),

  /// Restaurant, café, bar.
  food('food'),

  /// Pharmacie, clinique, hôpital.
  health('health'),

  /// Gare, station, arrêt.
  transport('transport'),

  /// Quartier, commune, rue.
  area('area');

  const PlaceKind(this.code);

  /// Code du contrat API.
  final String code;

  /// Catégorie correspondant à [code], ou `null` si inconnue.
  static PlaceKind? fromCode(String? code) {
    for (final k in values) {
      if (k.code == code) return k;
    }
    return null;
  }
}
