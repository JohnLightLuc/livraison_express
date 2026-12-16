import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/auth/photo_source.dart';
import '../../domain/repositories/document_photo_repository.dart';
import '../datasources/auth/document_photo_data_source.dart';
import '../datasources/auth/permission_denied_exception.dart';

/// Implémentation de [DocumentPhotoRepository] : convertit les exceptions en [Failure].
@LazySingleton(as: DocumentPhotoRepository)
class DocumentPhotoRepositoryImpl implements DocumentPhotoRepository {
  /// Crée le repository.
  const DocumentPhotoRepositoryImpl(this._source);

  final DocumentPhotoDataSource _source;

  @override
  Future<Result<String?>> pick({
    required PhotoSource source,
    required bool frontCamera,
  }) async {
    try {
      return Success(
        await _source.pick(source: source, frontCamera: frontCamera),
      );
    } on PermissionDeniedException {
      return const ErrorResult(ForbiddenFailure());
    } catch (_) {
      return const ErrorResult(UnknownFailure());
    }
  }
}
