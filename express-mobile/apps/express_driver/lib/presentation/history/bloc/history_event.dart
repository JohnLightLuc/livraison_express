import 'package:equatable/equatable.dart';

part 'history_next_page_requested.dart';
part 'history_refreshed.dart';
part 'history_started.dart';

sealed class HistoryEvent extends Equatable {
  const HistoryEvent();

  @override
  List<Object?> get props => const [];
}
