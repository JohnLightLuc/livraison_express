import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/usecases/auth/request_otp_use_case.dart';
import '../../../domain/usecases/auth/verify_otp_params.dart';
import '../../../domain/usecases/auth/verify_otp_use_case.dart';
import 'otp_event.dart';
import 'otp_state.dart';
import 'otp_status.dart';

/// BLoC de l'écran du code SMS : saisie, vérification automatique, renvoi.
@injectable
class OtpBloc extends Bloc<OtpEvent, OtpState> {
  /// Crée le BLoC ; ne reçoit que des use cases.
  OtpBloc(this._verifyOtp, this._requestOtp) : super(const OtpState()) {
    on<OtpStarted>(_onStarted, transformer: restartable());
    on<OtpCodeChanged>(_onCodeChanged, transformer: sequential());
    on<OtpResendRequested>(_onResendRequested, transformer: droppable());
  }

  final VerifyOtpUseCase _verifyOtp;
  final RequestOtpUseCase _requestOtp;

  Future<void> _onStarted(OtpStarted event, Emitter<OtpState> emit) async {
    emit(state.copyWith(phone: event.phone, secondsLeft: event.resendSeconds));
    await emit.forEach<int>(
      Stream<int>.periodic(
        const Duration(seconds: 1),
        (i) => event.resendSeconds - i - 1,
      ).take(event.resendSeconds),
      onData: (left) => state.copyWith(secondsLeft: left),
    );
  }

  Future<void> _onCodeChanged(
    OtpCodeChanged event,
    Emitter<OtpState> emit,
  ) async {
    if (state.isBusy) return;
    final digits = phoneDigits(event.value);
    final code = digits.length > OtpState.codeLength
        ? digits.substring(0, OtpState.codeLength)
        : digits;
    emit(state.copyWith(status: OtpStatus.idle, code: code));
    if (code.length == OtpState.codeLength) {
      await _verify(code, emit);
    }
  }

  Future<void> _onResendRequested(
    OtpResendRequested event,
    Emitter<OtpState> emit,
  ) async {
    if (!state.canResend) return;
    final result = await _requestOtp(state.phone);
    switch (result) {
      case Success(:final value):
        emit(
          state.copyWith(
            code: '',
            status: OtpStatus.idle,
            resendCount: state.resendCount + 1,
          ),
        );
        add(
          OtpStarted(
            phone: state.phone,
            resendSeconds: value.resendAfterSeconds,
          ),
        );
      case ErrorResult(:final failure):
        emit(
          state.copyWith(
            status: OtpStatus.failure,
            failure: failure,
            errorTick: state.errorTick + 1,
          ),
        );
    }
  }

  Future<void> _verify(String code, Emitter<OtpState> emit) async {
    emit(state.copyWith(status: OtpStatus.verifying));
    final result = await _verifyOtp(
      VerifyOtpParams(phone: state.phone, code: code),
    );
    switch (result) {
      case Success():
        emit(state.copyWith(status: OtpStatus.verified));
      case ErrorResult(:final failure):
        emit(
          state.copyWith(
            status: OtpStatus.failure,
            code: '',
            failure: failure,
            errorTick: state.errorTick + 1,
          ),
        );
    }
  }
}
