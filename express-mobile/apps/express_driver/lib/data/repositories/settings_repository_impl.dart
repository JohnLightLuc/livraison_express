import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/settings/theme_preference.dart';
import '../../domain/repositories/settings_repository.dart';
import '../local/settings_store.dart';

/// Implémentation de [SettingsRepository] : convertit les exceptions en [Failure].
@LazySingleton(as: SettingsRepository)
class SettingsRepositoryImpl implements SettingsRepository {
  /// Crée le repository.
  const SettingsRepositoryImpl(this._store);

  final SettingsStore _store;

  @override
  Future<Result<ThemePreference>> readTheme() async {
    try {
      return Success(
        ThemePreference.fromCode(_store.readThemeCode()) ??
            ThemePreference.light,
      );
    } catch (_) {
      return const ErrorResult(UnknownFailure());
    }
  }

  @override
  Future<Result<void>> saveTheme(ThemePreference preference) async {
    try {
      await _store.writeThemeCode(preference.code);
      return const Success(null);
    } catch (_) {
      return const ErrorResult(UnknownFailure());
    }
  }

  @override
  Future<Result<bool>> readOnboardingSeen() async {
    try {
      return Success(_store.readOnboardingSeen());
    } catch (_) {
      return const ErrorResult(UnknownFailure());
    }
  }

  @override
  Future<Result<void>> markOnboardingSeen() async {
    try {
      await _store.writeOnboardingSeen(seen: true);
      return const Success(null);
    } catch (_) {
      return const ErrorResult(UnknownFailure());
    }
  }
}
