import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:express_driver/domain/entities/auth/account.dart';
import 'package:express_driver/domain/entities/auth/otp_challenge.dart';
import 'package:express_driver/domain/usecases/auth/request_otp_use_case.dart';
import 'package:express_driver/domain/usecases/auth/verify_otp_params.dart';
import 'package:express_driver/domain/usecases/auth/verify_otp_use_case.dart';
import 'package:express_driver/presentation/auth/bloc/otp_bloc.dart';
import 'package:express_driver/presentation/auth/bloc/otp_event.dart';
import 'package:express_driver/presentation/auth/bloc/otp_state.dart';
import 'package:express_driver/presentation/auth/bloc/otp_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockVerifyOtp extends Mock implements VerifyOtpUseCase {}

class MockRequestOtp extends Mock implements RequestOtpUseCase {}

const settle = Duration(milliseconds: 20);

void main() {
  late MockVerifyOtp verifyOtp;
  late MockRequestOtp requestOtp;

  setUpAll(
    () => registerFallbackValue(const VerifyOtpParams(phone: '', code: '')),
  );
  setUp(() {
    verifyOtp = MockVerifyOtp();
    requestOtp = MockRequestOtp();
  });

  blocTest<OtpBloc, OtpState>(
    'le 4e chiffre déclenche la vérification automatique',
    build: () {
      when(() => verifyOtp(any())).thenAnswer(
        (_) async => const Success(
          Account(id: 'a', phone: '0708091011', status: AccountStatus.active),
        ),
      );
      return OtpBloc(verifyOtp, requestOtp);
    },
    seed: () => const OtpState(phone: '0708091011'),
    wait: settle,
    act: (b) => b.add(const OtpCodeChanged('4821')),
    verify: (b) {
      expect(b.state.status, OtpStatus.verified);
      verify(
        () =>
            verifyOtp(const VerifyOtpParams(phone: '0708091011', code: '4821')),
      ).called(1);
    },
  );

  blocTest<OtpBloc, OtpState>(
    'code refusé : efface la saisie et incrémente le compteur d\'erreurs',
    build: () {
      when(
        () => verifyOtp(any()),
      ).thenAnswer((_) async => const ErrorResult(InvalidCodeFailure()));
      return OtpBloc(verifyOtp, requestOtp);
    },
    seed: () => const OtpState(phone: '0708091011'),
    wait: settle,
    act: (b) => b.add(const OtpCodeChanged('0000')),
    verify: (b) {
      expect(b.state.status, OtpStatus.failure);
      expect(b.state.code, isEmpty);
      expect(b.state.errorTick, 1);
      expect(b.state.failure, const InvalidCodeFailure());
    },
  );

  blocTest<OtpBloc, OtpState>(
    'la suppression au clavier met le code à jour',
    build: () => OtpBloc(verifyOtp, requestOtp),
    seed: () => const OtpState(code: '48'),
    act: (b) => b.add(const OtpCodeChanged('4')),
    expect: () => [const OtpState(code: '4')],
  );

  blocTest<OtpBloc, OtpState>(
    'le renvoi est refusé tant que le compte à rebours court',
    build: () => OtpBloc(verifyOtp, requestOtp),
    seed: () => const OtpState(secondsLeft: 12),
    wait: settle,
    act: (b) => b.add(const OtpResendRequested()),
    verify: (_) => verifyNever(() => requestOtp(any())),
  );

  blocTest<OtpBloc, OtpState>(
    'renvoi possible à 0 s : nouveau code, compteur de renvois incrémenté',
    build: () {
      when(() => requestOtp('0708091011')).thenAnswer(
        (_) async => const Success(
          OtpChallenge(phone: '0708091011', resendAfterSeconds: 30),
        ),
      );
      return OtpBloc(verifyOtp, requestOtp);
    },
    seed: () => const OtpState(phone: '0708091011', code: '12'),
    wait: settle,
    act: (b) => b.add(const OtpResendRequested()),
    verify: (b) {
      expect(b.state.resendCount, 1);
      expect(b.state.code, isEmpty);
    },
  );
}
