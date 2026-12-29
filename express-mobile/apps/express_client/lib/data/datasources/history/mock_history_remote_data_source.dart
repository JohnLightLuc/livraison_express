import 'package:injectable/injectable.dart';

import '../../models/history/active_rides_model.dart';
import '../../models/history/past_ride_model.dart';
import '../../models/history/ride_history_page_model.dart';
import '../auth/mock_latency.dart';
import 'history_remote_data_source.dart';

/// Simulacre de l'historique : quelques courses sur une seule page.
@lazySingleton
class MockHistoryRemoteDataSource implements HistoryRemoteDataSource {
  /// Crée le simulacre.
  const MockHistoryRemoteDataSource();

  @override
  Stream<ActiveRidesModel> watchActive() =>
      Stream.value(const ActiveRidesModel(rides: [], canOrder: true));

  @override
  Future<RideHistoryPageModel> page(int page) async {
    await Future<void>.delayed(kMockLatency ~/ 2);
    final now = DateTime.now();
    return RideHistoryPageModel(
      page: page,
      lastPage: 1,
      rides: page > 1
          ? const []
          : [
              PastRideModel(
                id: 'h1',
                statusCode: 'delivered',
                pickupName: 'Plateau Cathédrale',
                dropoffName: 'Angré 8e tranche',
                price: 1800,
                createdAt: now.subtract(const Duration(hours: 2)),
                counterpartName: 'Yao',
                myRating: 5,
              ),
              PastRideModel(
                id: 'h2',
                statusCode: 'cancelled',
                pickupName: 'Marcory Zone 4',
                dropoffName: 'Treichville Arras',
                price: 1200,
                createdAt: now.subtract(const Duration(days: 1)),
              ),
            ],
    );
  }
}
