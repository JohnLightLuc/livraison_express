import 'package:equatable/equatable.dart';

part 'app_info_started.dart';

sealed class AppInfoEvent extends Equatable {
  const AppInfoEvent();

  @override
  List<Object?> get props => const [];
}
