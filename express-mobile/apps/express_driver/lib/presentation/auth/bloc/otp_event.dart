import 'package:equatable/equatable.dart';

part 'otp_started.dart';
part 'otp_code_changed.dart';
part 'otp_resend_requested.dart';

sealed class OtpEvent extends Equatable {
  const OtpEvent();

  @override
  List<Object?> get props => const [];
}
