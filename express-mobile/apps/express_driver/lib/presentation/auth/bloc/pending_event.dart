import 'package:equatable/equatable.dart';

part 'pending_refresh_requested.dart';
part 'pending_started.dart';

sealed class PendingEvent extends Equatable {
  const PendingEvent();

  @override
  List<Object?> get props => const [];
}
