import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../entities/history/active_rides.dart';
import '../../repositories/history_repository.dart';

/// Courses en cours du client, mises à jour au fil des changements.
@injectable
class WatchActiveRidesUseCase {
  /// Crée le cas d'usage.
  const WatchActiveRidesUseCase(this._repository);

  final HistoryRepository _repository;

  /// Écoute les courses en cours.
  Stream<Result<ActiveRides>> call() => _repository.watchActive();
}
