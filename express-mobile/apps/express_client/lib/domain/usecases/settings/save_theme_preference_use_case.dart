import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../entities/settings/theme_preference.dart';
import '../../repositories/settings_repository.dart';

/// Enregistre l'apparence choisie.
@injectable
class SaveThemePreferenceUseCase implements UseCase<void, ThemePreference> {
  /// Crée le cas d'usage.
  const SaveThemePreferenceUseCase(this._repository);

  final SettingsRepository _repository;

  @override
  Future<Result<void>> call(ThemePreference params) =>
      _repository.saveTheme(params);
}
