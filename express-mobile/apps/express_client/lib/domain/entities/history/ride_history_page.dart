import 'package:equatable/equatable.dart';

import 'past_ride.dart';

/// Une page de l'historique des courses.
final class RideHistoryPage extends Equatable {
  /// Crée une page.
  const RideHistoryPage({
    required this.rides,
    required this.page,
    required this.hasMore,
  });

  /// Courses de la page, de la plus récente à la plus ancienne.
  final List<PastRide> rides;

  /// Numéro de la page (à partir de 1).
  final int page;

  /// Vrai s'il reste des pages plus anciennes.
  final bool hasMore;

  @override
  List<Object?> get props => [rides, page, hasMore];
}
