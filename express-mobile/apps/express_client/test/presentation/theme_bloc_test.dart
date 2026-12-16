import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:express_client/domain/entities/settings/theme_preference.dart';
import 'package:express_client/domain/usecases/settings/read_theme_preference_use_case.dart';
import 'package:express_client/domain/usecases/settings/save_theme_preference_use_case.dart';
import 'package:express_client/presentation/settings/bloc/theme_bloc.dart';
import 'package:express_client/presentation/settings/bloc/theme_event.dart';
import 'package:express_client/presentation/settings/bloc/theme_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRead extends Mock implements ReadThemePreferenceUseCase {}

class MockSave extends Mock implements SaveThemePreferenceUseCase {}

void main() {
  late MockRead read;
  late MockSave save;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(ThemePreference.system);
  });
  setUp(() {
    read = MockRead();
    save = MockSave();
    when(() => save(any())).thenAnswer((_) async => const Success(null));
  });

  blocTest<ThemeBloc, ThemeState>(
    "le démarrage lit l'apparence enregistrée",
    build: () {
      when(
        () => read(any()),
      ).thenAnswer((_) async => const Success(ThemePreference.dark));
      return ThemeBloc(read, save);
    },
    act: (b) => b.add(const ThemeStarted()),
    expect: () => [
      const ThemeState(preference: ThemePreference.dark, loaded: true),
    ],
  );

  blocTest<ThemeBloc, ThemeState>(
    "échec de lecture : retombe sur l'apparence automatique",
    build: () {
      when(
        () => read(any()),
      ).thenAnswer((_) async => const ErrorResult(UnknownFailure()));
      return ThemeBloc(read, save);
    },
    act: (b) => b.add(const ThemeStarted()),
    expect: () => [const ThemeState(loaded: true)],
  );

  blocTest<ThemeBloc, ThemeState>(
    "choisir une apparence l'applique et l'enregistre",
    build: () => ThemeBloc(read, save),
    act: (b) => b.add(const ThemePreferenceSelected(ThemePreference.light)),
    expect: () => [
      const ThemeState(preference: ThemePreference.light, loaded: true),
    ],
    verify: (_) => verify(() => save(ThemePreference.light)).called(1),
  );
}
