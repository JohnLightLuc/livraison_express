import 'package:equatable/equatable.dart';

import '../../entities/order/geo_point.dart';

/// Paramètres de suivi d'une course.
final class WatchTrackingParams extends Equatable {
  /// Crée les paramètres.
  const WatchTrackingParams({required this.orderId, required this.path});

  /// Commande suivie.
  final String orderId;

  /// Tracé du trajet de livraison.
  final List<GeoPoint> path;

  @override
  List<Object?> get props => [orderId, path];
}
