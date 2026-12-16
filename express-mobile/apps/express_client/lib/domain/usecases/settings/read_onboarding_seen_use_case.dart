import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../repositories/settings_repository.dart';

/// Indique si l'introduction a déjà été vue.
@injectable
class ReadOnboardingSeenUseCase implements UseCase<bool, NoParams> {
  /// Crée le cas d'usage.
  const ReadOnboardingSeenUseCase(this._repository);

  final SettingsRepository _repository;

  @override
  Future<Result<bool>> call(NoParams params) =>
      _repository.readOnboardingSeen();
}
