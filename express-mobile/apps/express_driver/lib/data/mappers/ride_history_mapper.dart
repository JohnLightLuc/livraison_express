import '../../domain/entities/history/history_status.dart';
import '../../domain/entities/history/past_ride.dart';
import '../../domain/entities/history/ride_history_page.dart';
import '../models/history/ride_history_page_model.dart';

/// Convertit [RideHistoryPageModel] en [RideHistoryPage].
abstract final class RideHistoryMapper {
  /// Entité métier ; une course au statut inconnu est ignorée.
  static RideHistoryPage toEntity(RideHistoryPageModel model) =>
      RideHistoryPage(
        page: model.page,
        hasMore: model.page < model.lastPage,
        rides: [
          for (final r in model.rides)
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
        ],
      );
}
