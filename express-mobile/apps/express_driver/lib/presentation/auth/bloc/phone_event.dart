import 'package:equatable/equatable.dart';

part 'phone_changed.dart';
part 'phone_submitted.dart';

sealed class PhoneEvent extends Equatable {
  const PhoneEvent();

  @override
  List<Object?> get props => const [];
}
