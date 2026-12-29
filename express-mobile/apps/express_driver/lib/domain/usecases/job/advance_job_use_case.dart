import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../entities/job/job_progress.dart';
import '../../repositories/dispatch_repository.dart';
import 'advance_job_params.dart';

/// Fait avancer la course : colis récupéré, puis livraison confirmée.
@injectable
class AdvanceJobUseCase implements UseCase<JobProgress, AdvanceJobParams> {
  /// Crée le cas d'usage.
  const AdvanceJobUseCase(this._repository);

  final DispatchRepository _repository;

  @override
  Future<Result<JobProgress>> call(AdvanceJobParams params) =>
      _repository.advance(params.jobId, proof: params.proof);
}
