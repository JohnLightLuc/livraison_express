import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../repositories/dispatch_repository.dart';
import 'rate_client_params.dart';

/// Note le client après la livraison.
@injectable
class RateClientUseCase implements UseCase<void, RateClientParams> {
  /// Crée le cas d'usage.
  const RateClientUseCase(this._repository);

  final DispatchRepository _repository;

  @override
  Future<Result<void>> call(RateClientParams params) =>
      _repository.rateClient(jobId: params.jobId, score: params.score);
}
