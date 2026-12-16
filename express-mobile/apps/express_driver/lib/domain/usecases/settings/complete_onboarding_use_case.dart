import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../repositories/settings_repository.dart';

/// Enregistre que l'introduction a été vue : elle ne s'affichera plus.
@injectable
class CompleteOnboardingUseCase implements UseCase<void, NoParams> {
  /// Crée le cas d'usage.
  const CompleteOnboardingUseCase(this._repository);

  final SettingsRepository _repository;

  @override
  Future<Result<void>> call(NoParams params) =>
      _repository.markOnboardingSeen();
}
