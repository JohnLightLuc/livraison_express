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

  /// Modes que l'on peut commander : ceux du serveur, ou tous avec les simulacres.
  ///
  /// Le serveur retire un mode plus lent sans être moins cher, ou désactivé.
  List<DeliveryMode> get availableModes => modes.isEmpty
      ? DeliveryMode.values
      : [
          for (final mode in DeliveryMode.values)
            if (modes.containsKey(mode)) mode,
        ];

  /// [preferred] s'il est disponible, sinon le standard, sinon le premier disponible.
  DeliveryMode pick(DeliveryMode preferred) {
    final available = availableModes;
    if (available.contains(preferred)) return preferred;
    if (available.contains(DeliveryMode.standard)) return DeliveryMode.standard;
    return available.first;
  }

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
