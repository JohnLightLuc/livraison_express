import '../../models/order/place_model.dart';

/// Position de l'appareil.
abstract interface class LocationDataSource {
  /// Lieu correspondant à la position actuelle, ou `null` si elle est
  /// indisponible (autorisation refusée, GPS coupé).
  Future<PlaceModel?> currentPlace();
}
