import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../entities/job/ongoing_job.dart';
import '../../repositories/dispatch_repository.dart';

/// Retrouve la course acceptée et pas encore livrée (après un redémarrage de l'appli).
@injectable
class ResumeJobUseCase implements UseCase<OngoingJob?, NoParams> {
  /// Crée le cas d'usage.
  const ResumeJobUseCase(this._repository);

  final DispatchRepository _repository;

  @override
  Future<Result<OngoingJob?>> call(NoParams params) => _repository.ongoing();
}
