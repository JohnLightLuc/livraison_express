import '../../models/history/ride_history_page_model.dart';

/// Appels distants de l'historique des courses.
abstract interface class HistoryRemoteDataSource {
  /// Page [page] de l'historique (1 : les plus récentes).
  Future<RideHistoryPageModel> page(int page);
}
