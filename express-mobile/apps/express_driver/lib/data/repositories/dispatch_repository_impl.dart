import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/job/delivery_proof.dart';
import '../../domain/entities/job/job_progress.dart';
import '../../domain/entities/job/job_request.dart';
import '../../domain/repositories/dispatch_repository.dart';
import '../datasources/auth/network_exception.dart';
import '../datasources/auth/permission_denied_exception.dart';
import '../datasources/job/dispatch_remote_data_source.dart';
import '../datasources/job/offer_not_chosen_exception.dart';
import '../mappers/job_progress_mapper.dart';
import '../mappers/job_request_mapper.dart';
import '../models/job/delivery_proof_model.dart';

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
    } on PermissionDeniedException {
      yield const ErrorResult(ForbiddenFailure());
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
  Future<Result<JobProgress>> advance(String jobId, {DeliveryProof? proof}) =>
      _guard(() async {
        final model = await _remote.advance(
          jobId,
          proof: proof == null
              ? null
              : DeliveryProofModel(
                  code: proof.code,
                  photoPath: proof.photoPath,
                ),
        );
        return JobProgressMapper.toEntity(model);
      });

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } on NetworkException {
      return const ErrorResult(NetworkFailure());
    } on OfferNotChosenException {
      return const ErrorResult(OfferNotChosenFailure());
    } on PermissionDeniedException {
      return const ErrorResult(ForbiddenFailure());
    } catch (_) {
      return const ErrorResult(UnknownFailure());
    }
  }
}
