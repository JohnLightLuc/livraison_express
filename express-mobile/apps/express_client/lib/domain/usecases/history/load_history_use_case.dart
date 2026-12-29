import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../entities/history/ride_history_page.dart';
import '../../repositories/history_repository.dart';
import 'load_history_params.dart';

/// Charge une page de l'historique des courses.
@injectable
class LoadHistoryUseCase
    implements UseCase<RideHistoryPage, LoadHistoryParams> {
  /// Crée le cas d'usage.
  const LoadHistoryUseCase(this._repository);

  final HistoryRepository _repository;

  @override
  Future<Result<RideHistoryPage>> call(LoadHistoryParams params) =>
      _repository.page(params.page);
}
