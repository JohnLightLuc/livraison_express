import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../repositories/dispatch_repository.dart';
import 'accept_job_params.dart';

/// Accepte une demande de course, éventuellement avec une contre-offre.
@injectable
class AcceptJobUseCase implements UseCase<void, AcceptJobParams> {
  /// Crée le cas d'usage.
  const AcceptJobUseCase(this._repository);

  final DispatchRepository _repository;

  @override
  Future<Result<void>> call(AcceptJobParams params) =>
      _repository.accept(requestId: params.requestId, price: params.price);
}
