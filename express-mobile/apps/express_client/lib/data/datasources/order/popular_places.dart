import '../../models/order/place_model.dart';

/// Lieux populaires d'Abidjan : suggestions par défaut et base du simulacre.
abstract final class PopularPlaces {
  /// Préfixe des identifiants locaux (par opposition aux identifiants Google).
  static const String idPrefix = 'static:';

  /// Lieux connus.
  static const List<PlaceModel> all = [
    PlaceModel(
      id: 'static:angre',
      name: 'Angré 8e tranche',
      area: 'Cocody',
      latitude: 5.4067,
      longitude: -3.9936,
    ),
    PlaceModel(
      id: 'static:riviera',
      name: 'Riviera Palmeraie',
      area: 'Cocody',
      latitude: 5.3834,
      longitude: -3.9786,
    ),
    PlaceModel(
      id: 'static:deux-plateaux',
      name: 'Deux-Plateaux Vallon',
      area: 'Cocody',
      latitude: 5.3697,
      longitude: -4.0034,
    ),
    PlaceModel(
      id: 'static:plateau',
      name: 'Plateau Cathédrale',
      area: 'Plateau',
      latitude: 5.3239,
      longitude: -4.0194,
    ),
    PlaceModel(
      id: 'static:treichville',
      name: 'Treichville Arras',
      area: 'Treichville',
      latitude: 5.2979,
      longitude: -4.0095,
    ),
    PlaceModel(
      id: 'static:marcory',
      name: 'Marcory Zone 4',
      area: 'Marcory',
      latitude: 5.2933,
      longitude: -3.9833,
    ),
    PlaceModel(
      id: 'static:yopougon',
      name: 'Yopougon Siporex',
      area: 'Yopougon',
      latitude: 5.3417,
      longitude: -4.0889,
    ),
    PlaceModel(
      id: 'static:abobo',
      name: 'Abobo Gare',
      area: 'Abobo',
      latitude: 5.4167,
      longitude: -4.0167,
    ),
    PlaceModel(
      id: 'static:bingerville',
      name: 'Bingerville Centre',
      area: 'Bingerville',
      latitude: 5.3556,
      longitude: -3.8886,
    ),
  ];

  /// Lieu d'identifiant [id], ou `null`.
  static PlaceModel? byId(String id) {
    for (final p in all) {
      if (p.id == id) return p;
    }
    return null;
  }
}
