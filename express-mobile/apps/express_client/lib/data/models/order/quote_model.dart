import 'geo_point_model.dart';

/// Estimation de trajet telle que renvoyée par l'API.
final class QuoteModel {
  /// Crée un modèle d'estimation.
  const QuoteModel({
    required this.distanceKm,
    required this.durationMinutes,
    required this.standardPrice,
    this.path = const [],
  });

  /// Distance, en kilomètres.
  final double distanceKm;

  /// Durée, en minutes.
  final int durationMinutes;

  /// Prix standard, en FCFA.
  final int standardPrice;

  /// Tracé du trajet.
  final List<GeoPointModel> path;
}
