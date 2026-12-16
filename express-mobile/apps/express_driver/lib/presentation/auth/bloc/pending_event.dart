import 'package:equatable/equatable.dart';

part 'pending_approval_simulated.dart';

sealed class PendingEvent extends Equatable {
  const PendingEvent();

  @override
  List<Object?> get props => const [];
}
