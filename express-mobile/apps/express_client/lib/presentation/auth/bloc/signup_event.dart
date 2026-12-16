import 'package:equatable/equatable.dart';

part 'signup_first_name_changed.dart';
part 'signup_last_name_changed.dart';
part 'signup_submitted.dart';

sealed class SignupEvent extends Equatable {
  const SignupEvent();

  @override
  List<Object?> get props => const [];
}
