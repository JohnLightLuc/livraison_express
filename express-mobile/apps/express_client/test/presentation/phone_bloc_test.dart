import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:express_client/domain/entities/auth/otp_challenge.dart';
import 'package:express_client/domain/usecases/auth/request_otp_use_case.dart';
import 'package:express_client/presentation/auth/bloc/phone_bloc.dart';
import 'package:express_client/presentation/auth/bloc/phone_event.dart';
import 'package:express_client/presentation/auth/bloc/phone_state.dart';
import 'package:express_client/presentation/auth/bloc/phone_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRequestOtp extends Mock implements RequestOtpUseCase {}

const settle = Duration(milliseconds: 20);

void typeDigits(PhoneBloc bloc, String digits) =>
    bloc.add(PhoneChanged(digits));

void main() {
  late MockRequestOtp requestOtp;
  setUp(() => requestOtp = MockRequestOtp());

  blocTest<PhoneBloc, PhoneState>(
    'ignore les séparateurs et plafonne à 10 chiffres',
    build: () => PhoneBloc(requestOtp),
    wait: settle,
    act: (b) => typeDigits(b, '07 08 09 10 11 9'),
    verify: (b) => expect(b.state.phone, '0708091011'),
  );

  blocTest<PhoneBloc, PhoneState>(
    'n\'envoie rien tant que le numéro est incomplet',
    build: () => PhoneBloc(requestOtp),
    wait: settle,
    act: (b) async {
      typeDigits(b, '0');
      await Future<void>.delayed(Duration.zero);
      b.add(const PhoneSubmitted());
    },
    verify: (_) => verifyNever(() => requestOtp(any())),
  );

  blocTest<PhoneBloc, PhoneState>(
    'numéro complet : envoie le code puis passe à sent',
    build: () {
      when(() => requestOtp('0708091011')).thenAnswer(
        (_) async => const Success(
          OtpChallenge(phone: '0708091011', resendAfterSeconds: 30),
        ),
      );
      return PhoneBloc(requestOtp);
    },
    wait: settle,
    act: (b) async {
      typeDigits(b, '0708091011');
      await Future<void>.delayed(Duration.zero);
      b.add(const PhoneSubmitted());
    },
    verify: (b) {
      expect(b.state.status, PhoneStatus.sent);
      expect(b.state.challenge?.resendAfterSeconds, 30);
    },
  );

  blocTest<PhoneBloc, PhoneState>(
    'échec : conserve le numéro et expose la Failure',
    build: () {
      when(
        () => requestOtp(any()),
      ).thenAnswer((_) async => const ErrorResult(NetworkFailure()));
      return PhoneBloc(requestOtp);
    },
    wait: settle,
    act: (b) async {
      typeDigits(b, '0708091011');
      await Future<void>.delayed(Duration.zero);
      b.add(const PhoneSubmitted());
    },
    verify: (b) {
      expect(b.state.status, PhoneStatus.failure);
      expect(b.state.failure, const NetworkFailure());
      expect(b.state.phone, '0708091011');
    },
  );
}
