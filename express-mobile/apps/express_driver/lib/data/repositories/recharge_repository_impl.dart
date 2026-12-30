import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/recharge/payment_status.dart';
import '../../domain/entities/recharge/recharge_options.dart';
import '../../domain/repositories/recharge_repository.dart';
import '../datasources/auth/network_exception.dart';
import '../datasources/auth/rate_limited_exception.dart';
import '../datasources/config/config_remote_data_source.dart';
import '../datasources/payment/payment_page_launcher.dart';
import '../datasources/payment/payment_remote_data_source.dart';
import '../datasources/payment/payment_unavailable_exception.dart';
import '../mappers/recharge_options_mapper.dart';

/// Implémentation de [RechargeRepository] : convertit les exceptions en [Failure].
@LazySingleton(as: RechargeRepository)
class RechargeRepositoryImpl implements RechargeRepository {
  /// Crée le repository.
  const RechargeRepositoryImpl(this._config, this._payments, this._launcher);

  final ConfigRemoteDataSource _config;
  final PaymentRemoteDataSource _payments;
  final PaymentPageLauncher _launcher;

  @override
  Future<Result<RechargeOptions>> readOptions() async {
    try {
      return Success(RechargeOptionsMapper.toEntity(await _config.read()));
    } on NetworkException {
      return const ErrorResult(NetworkFailure());
    } catch (_) {
      return const ErrorResult(UnknownFailure());
    }
  }

  @override
  Future<Result<String>> pay({
    required int amount,
    required String methodId,
  }) async {
    try {
      final payment = await _payments.create(
        amount: amount,
        methodId: methodId,
      );
      final url = payment.pageUrl;
      if (url != null && !await _launcher.open(url)) {
        return const ErrorResult(NotFoundFailure());
      }
      return Success(payment.id);
    } on PaymentUnavailableException {
      return const ErrorResult(ServerFailure());
    } on RateLimitedException {
      return const ErrorResult(RateLimitedFailure());
    } on NetworkException {
      return const ErrorResult(NetworkFailure());
    } catch (_) {
      return const ErrorResult(UnknownFailure());
    }
  }

  @override
  Stream<PaymentStatus> watchPayment(String paymentId) => _payments
      .watch(paymentId)
      .map((p) => PaymentStatus.fromCode(p.status) ?? PaymentStatus.pending)
      // Un refus du serveur termine le suivi sans résultat, comme la fin des relectures.
      .handleError((Object _) {});
}
