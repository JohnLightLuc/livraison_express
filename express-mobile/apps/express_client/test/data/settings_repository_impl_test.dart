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
}

void main() {
  test('par défaut ou code inconnu : apparence automatique', () async {
    final store = FakeStore();
    final repo = SettingsRepositoryImpl(store);
    expect(
      await repo.readTheme(),
      const Success<ThemePreference>(ThemePreference.system),
    );
    store.code = 'inconnu';
    expect(
      await repo.readTheme(),
      const Success<ThemePreference>(ThemePreference.system),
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
}
