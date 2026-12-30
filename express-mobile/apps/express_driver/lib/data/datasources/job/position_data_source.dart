import '../../models/job/geo_point_model.dart';

/// Position GPS de l'appareil.
abstract interface class PositionDataSource {
  /// Position actuelle ; lève `PermissionDeniedException` si l'accès est refusé.
  ///
  /// Le premier appel commence le suivi continu de la position, qui continue
  /// application en arrière-plan jusqu'à [release].
  Future<GeoPointModel> current();

  /// Arrête le suivi continu (livreur hors ligne).
  Future<void> release();
}
