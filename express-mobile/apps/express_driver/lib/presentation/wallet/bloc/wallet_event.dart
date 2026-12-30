import 'package:equatable/equatable.dart';

part 'wallet_started.dart';

sealed class WalletEvent extends Equatable {
  const WalletEvent();

  @override
  List<Object?> get props => const [];
}
