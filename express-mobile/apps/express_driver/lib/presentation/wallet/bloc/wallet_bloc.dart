import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/entities/job/wallet.dart';
import '../../../domain/usecases/job/recharge_wallet_use_case.dart';
import '../../../domain/usecases/job/watch_wallet_use_case.dart';
import 'wallet_event.dart';
import 'wallet_state.dart';
import 'wallet_status.dart';

/// BLoC des gains : crédit prépayé, activité du jour, recharge.
@singleton
class WalletBloc extends Bloc<WalletEvent, WalletState> {
  /// Crée le BLoC ; ne reçoit que des use cases.
  WalletBloc(this._watch, this._recharge) : super(const WalletState()) {
    on<WalletStarted>(_onStarted, transformer: restartable());
    on<WalletRechargeRequested>(_onRecharge, transformer: droppable());
  }

  final WatchWalletUseCase _watch;
  final RechargeWalletUseCase _recharge;

  Future<void> _onStarted(WalletStarted event, Emitter<WalletState> emit) =>
      emit.forEach<Result<Wallet>>(
        _watch(),
        onData: (result) => switch (result) {
          Success(:final value) => state.copyWith(
            status: state.status == WalletStatus.recharged
                ? WalletStatus.recharged
                : WalletStatus.ready,
            wallet: value,
          ),
          ErrorResult(:final failure) => state.copyWith(
            status: WalletStatus.failure,
            failure: failure,
          ),
        },
      );

  Future<void> _onRecharge(
    WalletRechargeRequested event,
    Emitter<WalletState> emit,
  ) async {
    emit(state.copyWith(status: WalletStatus.recharging));
    final result = await _recharge(event.amount);
    switch (result) {
      case Success():
        emit(state.copyWith(status: WalletStatus.recharged));
        emit(state.copyWith(status: WalletStatus.ready));
      case ErrorResult(:final failure):
        emit(state.copyWith(status: WalletStatus.failure, failure: failure));
        emit(state.copyWith(status: WalletStatus.ready));
    }
  }
}
