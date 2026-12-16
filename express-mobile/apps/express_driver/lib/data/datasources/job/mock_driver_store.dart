import 'dart:async';

import 'package:injectable/injectable.dart';

import '../../models/job/transaction_model.dart';
import '../../models/job/wallet_model.dart';

/// Crédit et activité du livreur, en mémoire (le backend n'est pas opérationnel).
@lazySingleton
class MockDriverStore {
  final StreamController<WalletModel> _controller =
      StreamController<WalletModel>.broadcast();
  int _balance = 5000;
  int _earnings = 0;
  int _deliveries = 0;
  int _sequence = 0;
  final List<TransactionModel> _transactions = [];

  /// Crédit minimum pour recevoir des courses.
  static const int minimumCredit = 500;

  /// Portefeuille actuel.
  WalletModel get current => WalletModel(
    balance: _balance,
    todayEarnings: _earnings,
    todayDeliveries: _deliveries,
    transactions: List.unmodifiable(_transactions.reversed.take(8)),
  );

  /// Flux du portefeuille : valeur actuelle puis changements.
  Stream<WalletModel> watch() async* {
    yield current;
    yield* _controller.stream;
  }

  /// Ajoute une recharge.
  void recharge(int amount) {
    _balance += amount;
    _transactions.add(
      TransactionModel(id: 't${_sequence++}', amount: amount, isRecharge: true),
    );
    _controller.add(current);
  }

  /// Enregistre une livraison : espèces gardées par le livreur, frais déduits du crédit.
  void settle({required int cash, required int commission}) {
    _balance -= commission;
    _earnings += cash - commission;
    _deliveries++;
    _transactions.add(
      TransactionModel(
        id: 't${_sequence++}',
        amount: -commission,
        isRecharge: false,
      ),
    );
    _controller.add(current);
  }

  /// Crédit suffisant pour recevoir des courses.
  bool get hasCredit => _balance >= minimumCredit;
}
