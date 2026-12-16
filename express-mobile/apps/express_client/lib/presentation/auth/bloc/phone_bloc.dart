import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/usecases/auth/request_otp_use_case.dart';
import 'phone_event.dart';
import 'phone_state.dart';
import 'phone_status.dart';

/// BLoC de la saisie du numéro ; l'OTP est dans `OtpBloc`.
@injectable
class PhoneBloc extends Bloc<PhoneEvent, PhoneState> {
  /// Crée le BLoC ; ne reçoit que des use cases.
  PhoneBloc(this._requestOtp) : super(const PhoneState()) {
    on<PhoneChanged>(_onChanged, transformer: sequential());
    on<PhoneSubmitted>(_onSubmitted, transformer: droppable());
  }

  final RequestOtpUseCase _requestOtp;

  void _onChanged(PhoneChanged event, Emitter<PhoneState> emit) {
    if (state.isBusy) return;
    final digits = phoneDigits(event.value);
    emit(
      state.copyWith(
        phone: digits.length > 10 ? digits.substring(0, 10) : digits,
      ),
    );
  }

  Future<void> _onSubmitted(
    PhoneSubmitted event,
    Emitter<PhoneState> emit,
  ) async {
    if (!state.canSubmit) return;
    emit(state.copyWith(status: PhoneStatus.sending));
    final result = await _requestOtp(state.phone);
    switch (result) {
      case Success(:final value):
        emit(state.copyWith(status: PhoneStatus.sent, challenge: value));
      case ErrorResult(:final failure):
        emit(state.copyWith(status: PhoneStatus.failure, failure: failure));
    }
  }
}
