import 'package:equatable/equatable.dart';

import 'delivery_mode.dart';
import 'geo_point.dart';
import 'price_range.dart';

/// Trajet estimé entre deux lieux.
final class RouteQuote extends Equatable {
  /// Crée une estimation.
  const RouteQuote({
    required this.distanceKm,
    required this.durationMinutes,
    required this.standardPrice,
    this.path = const [],
    this.id = '',
    this.modes = const {},
  });

  /// Distance, en kilomètres.
  final double distanceKm;

  /// Durée estimée, en minutes.
  final int durationMinutes;

  /// Prix standard recommandé, en FCFA.
  final int standardPrice;

  /// Tracé du trajet, pour la carte.
  final List<GeoPoint> path;

  /// Identifiant du devis côté serveur (vide avec les simulacres).
  final String id;

  /// Fourchette de prix par mode calculée par le serveur (vide avec les simulacres).
  final Map<DeliveryMode, PriceRange> modes;

  @override
  List<Object?> get props => [
    distanceKm,
    durationMinutes,
    standardPrice,
    path,
    id,
    modes,
  ];
}
