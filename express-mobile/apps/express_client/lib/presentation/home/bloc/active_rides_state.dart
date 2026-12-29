import 'package:equatable/equatable.dart';

import '../../../domain/entities/history/past_ride.dart';

/// Courses en cours affichées à l'accueil.
final class ActiveRidesState extends Equatable {
  /// Crée un état ; tant que rien n'est lu, le client peut commander.
  const ActiveRidesState({this.rides = const [], this.canOrder = true});

  /// Courses en cours.
  final List<PastRide> rides;

  /// Faux quand le nombre maximal de courses en cours est atteint.
  final bool canOrder;

  @override
  List<Object?> get props => [rides, canOrder];
}
