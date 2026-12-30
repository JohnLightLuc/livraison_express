import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/entities/recharge/payment_status.dart';
import '../../../domain/usecases/recharge/pay_recharge_params.dart';
import '../../../domain/usecases/recharge/pay_recharge_use_case.dart';
import '../../../domain/usecases/recharge/read_recharge_options_use_case.dart';
import '../../../domain/usecases/recharge/watch_payment_use_case.dart';
import 'recharge_event.dart';
import 'recharge_state.dart';
import 'recharge_status.dart';

/// BLoC de la recharge payée dans l'application.
///
/// Il survit au panneau : fermer celui-ci pendant le paiement ne perd pas le résultat.
@injectable
class RechargeBloc extends Bloc<RechargeEvent, RechargeState> {
  /// Crée le BLoC ; ne reçoit que des use cases.
  RechargeBloc(this._readOptions, this._pay, this._watchPayment)
    : super(const RechargeState()) {
    on<RechargeStarted>(_onStarted, transformer: droppable());
    // Pendant un paiement, le formulaire est figé : un changement rendrait le
    // bouton Payer et créerait un second paiement.
    on<RechargeAmountChanged>((event, emit) {
      if (!_paying) emit(state.withAmount(event.amount));
    });
    on<RechargeMethodSelected>((event, emit) {
      if (_paying) return;
      emit(
        state.copyWith(
          status: RechargeStatus.editing,
          methodId: event.methodId,
        ),
      );
    });
    on<RechargeSubmitted>(_onSubmitted, transformer: restartable());
    on<RechargeAbandoned>(
      (event, emit) => emit(state.copyWith(status: RechargeStatus.editing)),
    );
  }

  final ReadRechargeOptionsUseCase _readOptions;

  bool get _paying =>
      state.status == RechargeStatus.starting ||
      state.status == RechargeStatus.waiting;
  final PayRechargeUseCase _pay;
  final WatchPaymentUseCase _watchPayment;

  Future<void> _onStarted(
    RechargeStarted event,
    Emitter<RechargeState> emit,
  ) async {
    // Panneau rouvert pendant un paiement : on continue de l'attendre.
    if (state.status == RechargeStatus.starting ||
        state.status == RechargeStatus.waiting) {
      return;
    }
    emit(state.copyWith(status: RechargeStatus.loading));
    switch (await _readOptions(const NoParams())) {
      case Success(:final value):
        emit(state.copyWith(status: RechargeStatus.editing, options: value));
      case ErrorResult(:final failure):
        emit(state.copyWith(status: RechargeStatus.failure, failure: failure));
    }
  }

  Future<void> _onSubmitted(
    RechargeSubmitted event,
    Emitter<RechargeState> emit,
  ) async {
    if (!state.canPay) return;
    emit(state.copyWith(status: RechargeStatus.starting));
    final result = await _pay(
      PayRechargeParams(amount: state.amount!, methodId: state.methodId!),
    );
    switch (result) {
      case Success(:final value):
        emit(state.copyWith(status: RechargeStatus.waiting));
        await emit.onEach(
          _watchPayment(value),
          onData: (status) => _onPaymentStatus(status, emit),
        );
        // Suivi terminé sans réponse de l'opérateur : on ne laisse pas l'attente tourner.
        if (!emit.isDone && state.status == RechargeStatus.waiting) {
          emit(state.copyWith(status: RechargeStatus.unconfirmed));
        }
      case ErrorResult(:final failure):
        emit(state.copyWith(status: RechargeStatus.failure, failure: failure));
    }
  }

  void _onPaymentStatus(PaymentStatus status, Emitter<RechargeState> emit) {
    switch (status) {
      case PaymentStatus.pending:
        break;
      case PaymentStatus.succeeded:
        // Annoncé même si le livreur n'attendait plus : son crédit a changé.
        emit(state.copyWith(status: RechargeStatus.succeeded));
      case PaymentStatus.failed:
        if (state.status == RechargeStatus.waiting) {
          emit(state.copyWith(status: RechargeStatus.declined));
        }
    }
  }
}
