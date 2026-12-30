import 'package:equatable/equatable.dart';

part 'recharge_abandoned.dart';
part 'recharge_amount_changed.dart';
part 'recharge_method_selected.dart';
part 'recharge_started.dart';
part 'recharge_submitted.dart';

sealed class RechargeEvent extends Equatable {
  const RechargeEvent();

  @override
  List<Object?> get props => const [];
}
