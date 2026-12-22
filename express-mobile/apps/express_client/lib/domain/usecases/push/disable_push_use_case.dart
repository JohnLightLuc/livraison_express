import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../repositories/push_repository.dart';

/// Désactive les notifications push sur ce téléphone.
@injectable
class DisablePushUseCase implements UseCase<void, NoParams> {
  /// Crée le cas d'usage.
  const DisablePushUseCase(this._repository);

  final PushRepository _repository;

  @override
  Future<Result<void>> call(NoParams params) => _repository.disable();
}
