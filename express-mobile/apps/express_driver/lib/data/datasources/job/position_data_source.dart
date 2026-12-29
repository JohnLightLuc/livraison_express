import '../../models/job/geo_point_model.dart';

/// Position GPS de l'appareil.
abstract interface class PositionDataSource {
  /// Position actuelle ; lève `PermissionDeniedException` si l'accès est refusé.
  Future<GeoPointModel> current();
}
