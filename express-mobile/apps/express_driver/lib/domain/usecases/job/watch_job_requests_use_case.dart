import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../entities/job/job_request.dart';
import '../../repositories/dispatch_repository.dart';

/// Flux des demandes de course.
@injectable
class WatchJobRequestsUseCase {
  /// Crée le cas d'usage.
  const WatchJobRequestsUseCase(this._repository);

  final DispatchRepository _repository;

  /// Écoute les demandes.
  Stream<Result<JobRequest>> call() => _repository.watchRequests();
}
