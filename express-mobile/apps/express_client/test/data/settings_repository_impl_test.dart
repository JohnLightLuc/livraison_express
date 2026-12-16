import 'package:core/core.dart';
import 'package:express_client/data/local/settings_store.dart';
import 'package:express_client/data/repositories/settings_repository_impl.dart';
import 'package:express_client/domain/entities/settings/theme_preference.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeStore implements SettingsStore {
  String? code;

  @override
  String? readThemeCode() => code;

  @override
  Future<void> writeThemeCode(String value) async => code = value;

  bool seen = false;

  @override
  bool readOnboardingSeen() => seen;

  @override
  Future<void> writeOnboardingSeen({required bool seen}) async =>
      this.seen = seen;
}

void main() {
  test('par défaut ou code inconnu : apparence claire', () async {
    final store = FakeStore();
    final repo = SettingsRepositoryImpl(store);
    expect(
      await repo.readTheme(),
      const Success<ThemePreference>(ThemePreference.light),
    );
    store.code = 'inconnu';
    expect(
      await repo.readTheme(),
      const Success<ThemePreference>(ThemePreference.light),
    );
  });

  test("l'apparence enregistrée est relue", () async {
    final repo = SettingsRepositoryImpl(FakeStore());
    await repo.saveTheme(ThemePreference.dark);
    expect(
      await repo.readTheme(),
      const Success<ThemePreference>(ThemePreference.dark),
    );
  });

  test("l'introduction est marquée comme vue", () async {
    final store = FakeStore();
    final repo = SettingsRepositoryImpl(store);
    expect(await repo.readOnboardingSeen(), const Success<bool>(false));
    await repo.markOnboardingSeen();
    expect(await repo.readOnboardingSeen(), const Success<bool>(true));
  });
}
