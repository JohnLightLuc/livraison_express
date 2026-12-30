import 'package:equatable/equatable.dart';

import '../../../domain/entities/support/support_channel.dart';

part 'support_channel_opened.dart';
part 'support_started.dart';

sealed class SupportEvent extends Equatable {
  const SupportEvent();

  @override
  List<Object?> get props => const [];
}
