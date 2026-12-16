import '../order/geo_point_model.dart';

/// Instantané de suivi tel que renvoyé par l'API.
final class TrackingModel {
  /// Crée un modèle de suivi.
  const TrackingModel({
    required this.stageCode,
    required this.position,
    required this.etaMinutes,
  });

  /// Code de l'étape.
  final String stageCode;

  /// Position du livreur.
  final GeoPointModel position;

  /// Minutes restantes pour l'étape.
  final int etaMinutes;
}
