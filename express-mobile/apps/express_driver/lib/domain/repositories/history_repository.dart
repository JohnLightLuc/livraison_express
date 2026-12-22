import 'package:core/core.dart';

import '../entities/history/ride_history_page.dart';

/// Historique des courses du compte connecté.
abstract interface class HistoryRepository {
  /// Page [page] de l'historique (1 : les plus récentes).
  Future<Result<RideHistoryPage>> page(int page);
}
