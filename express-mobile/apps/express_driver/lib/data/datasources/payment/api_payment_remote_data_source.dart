import 'package:dio/dio.dart';

import '../../../domain/entities/recharge/payment_status.dart';
import '../../models/payment/payment_model.dart';
import '../auth/network_exception.dart';
import '../auth/rate_limited_exception.dart';
import '../live/live_updates_data_source.dart';
import '../live/polling_live_updates_data_source.dart';
import 'payment_remote_data_source.dart';
import 'payment_unavailable_exception.dart';

/// Recharges payées en ligne auprès du serveur Express (API v1).
class ApiPaymentRemoteDataSource implements PaymentRemoteDataSource {
  /// Crée la source ; [_dio] porte l'URL de base et le jeton d'accès.
  const ApiPaymentRemoteDataSource(
    this._dio, {
    this.pollEvery = const Duration(seconds: 4),
    this.maxPolls = 300,
    this._live = const PollingLiveUpdatesDataSource(),
  });

  static const int _clientError = 400;
  static const int _serverError = 500;
  static const Set<int> _retryable = {408, 429};

  final Dio _dio;
  final LiveUpdatesDataSource _live;

  /// Délai entre deux relectures.
  final Duration pollEvery;

  /// Nombre de relectures avant d'arrêter : le serveur crédite de toute façon.
  final int maxPolls;

  @override
  Future<PaymentModel> create({
    required int amount,
    required String methodId,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        'driver/payments',
        data: {'amount': amount, 'method': methodId},
      );
      return _payment(response);
    } on DioException catch (e) {
      throw switch (e.response?.statusCode) {
        null => const NetworkException(),
        429 => const RateLimitedException(),
        503 => const PaymentUnavailableException(),
        _ => e,
      };
    }
  }

  @override
  Stream<PaymentModel> watch(String id) async* {
    for (var i = 0; i < maxPolls; i++) {
      // Le crédit ajouté (temps réel) réveille aussitôt la relecture.
      await _live.wait(pollEvery);
      try {
        final response = await _dio.get<Map<String, dynamic>>(
          'driver/payments/$id',
        );
        final payment = _payment(response);
        yield payment;
        if (payment.status != PaymentStatus.pending.code) return;
      } on DioException catch (e) {
        // Réseau coupé pendant le passage chez l'opérateur, serveur occupé : on relira.
        // Un refus (session expirée, paiement introuvable) ne changera pas : on arrête.
        final status = e.response?.statusCode;
        if (status != null &&
            status >= _clientError &&
            status < _serverError &&
            !_retryable.contains(status)) {
          rethrow;
        }
        continue;
      }
    }
  }

  PaymentModel _payment(Response<Map<String, dynamic>> response) =>
      PaymentModel.fromJson(response.data!['data'] as Map<String, dynamic>);
}
