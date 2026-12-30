import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/entities/job/wallet.dart';
import '../../../domain/usecases/job/watch_wallet_use_case.dart';
import 'wallet_event.dart';
import 'wallet_state.dart';
import 'wallet_status.dart';

/// BLoC des gains : crédit prépayé et activité du jour. La recharge se fait
/// en agence : le serveur crédite le compte et le portefeuille se met à jour.
@singleton
class WalletBloc extends Bloc<WalletEvent, WalletState> {
  /// Crée le BLoC ; ne reçoit que des use cases.
  WalletBloc(this._watch) : super(const WalletState()) {
    on<WalletStarted>(_onStarted, transformer: restartable());
  }

  final WatchWalletUseCase _watch;

  Future<void> _onStarted(WalletStarted event, Emitter<WalletState> emit) =>
      emit.forEach<Result<Wallet>>(
        _watch(),
        onData: (result) => switch (result) {
          Success(:final value) => state.copyWith(
            status: WalletStatus.ready,
            wallet: value,
          ),
          ErrorResult(:final failure) => state.copyWith(
            status: WalletStatus.failure,
            failure: failure,
          ),
        },
      );
}
