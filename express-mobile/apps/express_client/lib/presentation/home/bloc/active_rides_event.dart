import 'package:equatable/equatable.dart';

part 'active_rides_started.dart';

sealed class ActiveRidesEvent extends Equatable {
  const ActiveRidesEvent();

  @override
  List<Object?> get props => const [];
}
