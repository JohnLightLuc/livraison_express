import 'package:equatable/equatable.dart';

part 'session_started.dart';
part 'session_sign_out_requested.dart';

sealed class SessionEvent extends Equatable {
  const SessionEvent();

  @override
  List<Object?> get props => const [];
}
