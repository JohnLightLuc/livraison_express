import 'package:equatable/equatable.dart';

import 'geo_point.dart';

/// Trajet estimé entre deux lieux.
final class RouteQuote extends Equatable {
  /// Crée une estimation.
  const RouteQuote({
    required this.distanceKm,
    required this.durationMinutes,
    required this.standardPrice,
    this.path = const [],
  });

  /// Distance, en kilomètres.
  final double distanceKm;

  /// Durée estimée, en minutes.
  final int durationMinutes;

  /// Prix standard recommandé, en FCFA.
  final int standardPrice;

  /// Tracé du trajet, pour la carte.
  final List<GeoPoint> path;

  @override
  List<Object?> get props => [distanceKm, durationMinutes, standardPrice, path];
}
