import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/job/job_progress.dart';
import '../../domain/entities/job/job_request.dart';
import '../../domain/repositories/dispatch_repository.dart';
import '../datasources/auth/network_exception.dart';
import '../datasources/job/dispatch_remote_data_source.dart';
import '../mappers/job_progress_mapper.dart';
import '../mappers/job_request_mapper.dart';

/// Implémentation de [DispatchRepository] : convertit les exceptions en [Failure].
@LazySingleton(as: DispatchRepository)
class DispatchRepositoryImpl implements DispatchRepository {
  /// Crée le repository.
  const DispatchRepositoryImpl(this._remote);

  final DispatchRemoteDataSource _remote;

  @override
  Stream<Result<JobRequest>> watchRequests() async* {
    try {
      await for (final model in _remote.watchRequests()) {
        yield Success(JobRequestMapper.toEntity(model));
      }
    } on NetworkException {
      yield const ErrorResult(NetworkFailure());
    } catch (_) {
      yield const ErrorResult(UnknownFailure());
    }
  }

  @override
  Future<Result<void>> accept({
    required String requestId,
    required int price,
  }) => _guard(() => _remote.accept(requestId: requestId, price: price));

  @override
  Future<Result<JobProgress>> advance(String jobId) => _guard(() async {
    return JobProgressMapper.toEntity(await _remote.advance(jobId));
  });

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } on NetworkException {
      return const ErrorResult(NetworkFailure());
    } catch (_) {
      return const ErrorResult(UnknownFailure());
    }
  }
}
