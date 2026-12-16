import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:express_driver/domain/usecases/settings/complete_onboarding_use_case.dart';
import 'package:express_driver/domain/usecases/settings/read_onboarding_seen_use_case.dart';
import 'package:express_driver/presentation/onboarding/bloc/onboarding_bloc.dart';
import 'package:express_driver/presentation/onboarding/bloc/onboarding_event.dart';
import 'package:express_driver/presentation/onboarding/bloc/onboarding_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRead extends Mock implements ReadOnboardingSeenUseCase {}

class MockComplete extends Mock implements CompleteOnboardingUseCase {}

void main() {
  late MockRead read;
  late MockComplete complete;

  setUpAll(() => registerFallbackValue(const NoParams()));
  setUp(() {
    read = MockRead();
    complete = MockComplete();
    when(() => complete(any())).thenAnswer((_) async => const Success(null));
  });

  blocTest<OnboardingBloc, OnboardingState>(
    "premier lancement : l'introduction n'est pas encore vue",
    build: () {
      when(() => read(any())).thenAnswer((_) async => const Success(false));
      return OnboardingBloc(read, complete);
    },
    act: (b) => b.add(const OnboardingStarted()),
    expect: () => [const OnboardingState(loaded: true)],
  );

  blocTest<OnboardingBloc, OnboardingState>(
    'déjà vue : état chargé avec seen à vrai',
    build: () {
      when(() => read(any())).thenAnswer((_) async => const Success(true));
      return OnboardingBloc(read, complete);
    },
    act: (b) => b.add(const OnboardingStarted()),
    expect: () => [const OnboardingState(seen: true, loaded: true)],
  );

  blocTest<OnboardingBloc, OnboardingState>(
    "terminer l'introduction l'enregistre",
    build: () => OnboardingBloc(read, complete),
    act: (b) => b.add(const OnboardingCompleted()),
    expect: () => [const OnboardingState(seen: true, loaded: true)],
    verify: (_) => verify(() => complete(any())).called(1),
  );
}
