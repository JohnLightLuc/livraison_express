import '../../domain/entities/history/active_rides.dart';
import '../../domain/entities/history/history_status.dart';
import '../../domain/entities/history/past_ride.dart';
import '../../domain/entities/history/ride_history_page.dart';
import '../models/history/active_rides_model.dart';
import '../models/history/past_ride_model.dart';
import '../models/history/ride_history_page_model.dart';

/// Convertit les modèles de l'historique en entités.
abstract final class RideHistoryMapper {
  /// Page de l'historique ; une course au statut inconnu est ignorée.
  static RideHistoryPage toEntity(RideHistoryPageModel model) =>
      RideHistoryPage(
        page: model.page,
        hasMore: model.page < model.lastPage,
        rides: _rides(model.rides),
      );

  /// Courses en cours ; un statut inconnu est ignoré.
  static ActiveRides active(ActiveRidesModel model) =>
      ActiveRides(rides: _rides(model.rides), canOrder: model.canOrder);

  static List<PastRide> _rides(List<PastRideModel> rides) => [
    for (final r in rides)
      if (HistoryStatus.fromCode(r.statusCode) case final status?)
        PastRide(
          id: r.id,
          status: status,
          pickupName: r.pickupName,
          dropoffName: r.dropoffName,
          price: r.price,
          createdAt: r.createdAt,
          counterpartName: r.counterpartName,
          myRating: r.myRating,
        ),
  ];
}
