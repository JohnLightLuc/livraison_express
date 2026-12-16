import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../entities/settings/theme_preference.dart';
import '../../repositories/settings_repository.dart';

/// Lit l'apparence enregistrée.
@injectable
class ReadThemePreferenceUseCase implements UseCase<ThemePreference, NoParams> {
  /// Crée le cas d'usage.
  const ReadThemePreferenceUseCase(this._repository);

  final SettingsRepository _repository;

  @override
  Future<Result<ThemePreference>> call(NoParams params) =>
      _repository.readTheme();
}
