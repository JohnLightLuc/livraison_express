import 'package:equatable/equatable.dart';

import '../order/geo_point.dart';
import 'ride_stage.dart';

/// Position du livreur et avancement de la course à un instant donné.
final class TrackingSnapshot extends Equatable {
  /// Crée un instantané.
  const TrackingSnapshot({
    required this.stage,
    required this.driverPosition,
    required this.etaMinutes,
  });

  /// Étape courante.
  final RideStage stage;

  /// Position du livreur.
  final GeoPoint driverPosition;

  /// Minutes restantes avant la fin de l'étape en cours.
  final int etaMinutes;

  @override
  List<Object?> get props => [stage, driverPosition, etaMinutes];
}
