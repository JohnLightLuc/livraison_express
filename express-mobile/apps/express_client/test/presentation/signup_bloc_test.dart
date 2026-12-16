import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:express_client/domain/entities/auth/account.dart';
import 'package:express_client/domain/entities/auth/profile_form_error.dart';
import 'package:express_client/domain/usecases/auth/complete_profile_params.dart';
import 'package:express_client/domain/usecases/auth/complete_profile_use_case.dart';
import 'package:express_client/domain/usecases/auth/validate_profile_use_case.dart';
import 'package:express_client/presentation/auth/bloc/signup_bloc.dart';
import 'package:express_client/presentation/auth/bloc/signup_event.dart';
import 'package:express_client/presentation/auth/bloc/signup_state.dart';
import 'package:express_client/presentation/auth/bloc/signup_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCompleteProfile extends Mock implements CompleteProfileUseCase {}

void main() {
  late MockCompleteProfile complete;

  setUpAll(
    () => registerFallbackValue(
      const CompleteProfileParams(firstName: '', lastName: ''),
    ),
  );
  setUp(() => complete = MockCompleteProfile());

  blocTest<SignupBloc, SignupState>(
    'noms trop courts : erreurs de saisie, aucun appel',
    build: () => SignupBloc(complete, const ValidateProfileUseCase()),
    wait: const Duration(milliseconds: 20),
    act: (b) => b
      ..add(const SignupFirstNameChanged('A'))
      ..add(const SignupSubmitted()),
    verify: (b) {
      expect(b.state.errors, {
        ProfileFormError.firstNameTooShort,
        ProfileFormError.lastNameTooShort,
      });
      verifyNever(() => complete(any()));
    },
  );

  blocTest<SignupBloc, SignupState>(
    'saisie valide : enregistre le profil',
    build: () {
      when(() => complete(any())).thenAnswer(
        (_) async => const Success(
          Account(
            id: 'a',
            phone: '0708091011',
            status: AccountStatus.active,
            firstName: 'Awa',
            lastName: 'Diabaté',
          ),
        ),
      );
      return SignupBloc(complete, const ValidateProfileUseCase());
    },
    wait: const Duration(milliseconds: 20),
    act: (b) => b
      ..add(const SignupFirstNameChanged('Awa'))
      ..add(const SignupLastNameChanged('Diabaté'))
      ..add(const SignupSubmitted()),
    verify: (b) {
      expect(b.state.status, SignupStatus.saved);
      verify(
        () => complete(
          const CompleteProfileParams(firstName: 'Awa', lastName: 'Diabaté'),
        ),
      ).called(1);
    },
  );

  blocTest<SignupBloc, SignupState>(
    'échec réseau : status failure et Failure exposée',
    build: () {
      when(
        () => complete(any()),
      ).thenAnswer((_) async => const ErrorResult(NetworkFailure()));
      return SignupBloc(complete, const ValidateProfileUseCase());
    },
    wait: const Duration(milliseconds: 20),
    act: (b) => b
      ..add(const SignupFirstNameChanged('Awa'))
      ..add(const SignupLastNameChanged('Diabaté'))
      ..add(const SignupSubmitted()),
    verify: (b) {
      expect(b.state.status, SignupStatus.failure);
      expect(b.state.failure, const NetworkFailure());
    },
  );
}
