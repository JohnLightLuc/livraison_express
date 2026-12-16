import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/job/wallet.dart';
import '../../domain/repositories/wallet_repository.dart';
import '../datasources/auth/network_exception.dart';
import '../datasources/job/insufficient_credit_exception.dart';
import '../datasources/job/wallet_remote_data_source.dart';
import '../mappers/wallet_mapper.dart';

/// Implémentation de [WalletRepository] : convertit les exceptions en [Failure].
@LazySingleton(as: WalletRepository)
class WalletRepositoryImpl implements WalletRepository {
  /// Crée le repository.
  const WalletRepositoryImpl(this._remote);

  final WalletRemoteDataSource _remote;

  @override
  Stream<Result<Wallet>> watchWallet() async* {
    try {
      await for (final model in _remote.watchWallet()) {
        yield Success(WalletMapper.toEntity(model));
      }
    } on NetworkException {
      yield const ErrorResult(NetworkFailure());
    } catch (_) {
      yield const ErrorResult(UnknownFailure());
    }
  }

  @override
  Future<Result<void>> recharge(int amount) =>
      _guard(() => _remote.recharge(amount));

  @override
  Future<Result<void>> ensureCredit() => _guard(_remote.ensureCredit);

  Future<Result<void>> _guard(Future<void> Function() action) async {
    try {
      await action();
      return const Success(null);
    } on InsufficientCreditException {
      return const ErrorResult(InsufficientCreditFailure());
    } on NetworkException {
      return const ErrorResult(NetworkFailure());
    } catch (_) {
      return const ErrorResult(UnknownFailure());
    }
  }
}
