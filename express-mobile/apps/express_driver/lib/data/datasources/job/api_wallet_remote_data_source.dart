import 'package:dio/dio.dart';

import '../../models/job/transaction_model.dart';
import '../../models/job/wallet_model.dart';
import '../auth/network_exception.dart';
import '../live/live_updates_data_source.dart';
import '../live/polling_live_updates_data_source.dart';
import 'insufficient_credit_exception.dart';
import 'wallet_remote_data_source.dart';

/// Crédit prépayé du livreur auprès du serveur Express (API v1).
///
/// Après une recharge, par appel ou en ligne, le serveur crédite le compte : l'application
/// relit simplement le solde.
class ApiWalletRemoteDataSource implements WalletRemoteDataSource {
  /// Crée la source ; [dio] porte l'URL de base et le jeton d'accès.
  ApiWalletRemoteDataSource(
    this._dio, {
    this.pollEvery = defaultPoll,
    this._live = const PollingLiveUpdatesDataSource(),
  });

  /// Intervalle de relecture par défaut.
  static const Duration defaultPoll = Duration(seconds: 15);

  static const String _rechargeType = 'recharge';

  final Dio _dio;
  final LiveUpdatesDataSource _live;

  /// Délai entre deux relectures du solde.
  final Duration pollEvery;

  @override
  Stream<WalletModel> watchWallet() async* {
    while (true) {
      yield _wallet(await _fetch());
      // Une recharge ou des frais (temps réel, notification) relisent aussitôt.
      await _live.wait(pollEvery);
    }
  }

  @override
  Future<void> ensureCredit() async {
    final data = await _fetch();
    if (data['can_receive_requests'] != true) {
      throw const InsufficientCreditException();
    }
  }

  Future<Map<String, dynamic>> _fetch() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('driver/wallet');
      return response.data!['data'] as Map<String, dynamic>;
    } on DioException catch (e) {
      if (e.response == null) throw const NetworkException();
      rethrow;
    }
  }

  WalletModel _wallet(Map<String, dynamic> data) {
    final today = data['today'] as Map<String, dynamic>;
    return WalletModel(
      balance: (data['balance'] as num).toInt(),
      todayEarnings: (today['net'] as num).toInt(),
      todayDeliveries: (today['deliveries'] as num).toInt(),
      transactions: [
        for (final t in data['transactions'] as List<dynamic>)
          TransactionModel(
            id: '${(t as Map<String, dynamic>)['id']}',
            amount: (t['amount'] as num).toInt(),
            isRecharge: t['type'] == _rechargeType,
          ),
      ],
    );
  }
}
