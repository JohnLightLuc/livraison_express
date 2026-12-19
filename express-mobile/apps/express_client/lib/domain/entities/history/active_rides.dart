import 'package:equatable/equatable.dart';

import 'past_ride.dart';

/// Courses en cours du client et droit de commander à nouveau.
final class ActiveRides extends Equatable {
  /// Crée l'état.
  const ActiveRides({required this.rides, required this.canOrder});

  /// Courses en cours (recherche ou suivi), de la plus récente à la plus ancienne.
  final List<PastRide> rides;

  /// Faux quand le nombre maximal de courses en cours est atteint.
  final bool canOrder;

  @override
  List<Object?> get props => [rides, canOrder];
}
