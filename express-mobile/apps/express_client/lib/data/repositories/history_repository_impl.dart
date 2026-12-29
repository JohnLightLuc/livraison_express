import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/history/active_rides.dart';
import '../../domain/entities/history/ride_history_page.dart';
import '../../domain/repositories/history_repository.dart';
import '../datasources/auth/network_exception.dart';
import '../datasources/history/history_remote_data_source.dart';
import '../mappers/ride_history_mapper.dart';

/// Implémentation de [HistoryRepository] : convertit les exceptions en [Failure].
@LazySingleton(as: HistoryRepository)
class HistoryRepositoryImpl implements HistoryRepository {
  /// Crée le repository.
  const HistoryRepositoryImpl(this._remote);

  final HistoryRemoteDataSource _remote;

  @override
  Stream<Result<ActiveRides>> watchActive() async* {
    try {
      await for (final model in _remote.watchActive()) {
        yield Success(RideHistoryMapper.active(model));
      }
    } on NetworkException {
      yield const ErrorResult(NetworkFailure());
    } catch (_) {
      yield const ErrorResult(UnknownFailure());
    }
  }

  @override
  Future<Result<RideHistoryPage>> page(int page) async {
    try {
      return Success(RideHistoryMapper.toEntity(await _remote.page(page)));
    } on NetworkException {
      return const ErrorResult(NetworkFailure());
    } catch (_) {
      return const ErrorResult(UnknownFailure());
    }
  }
}
