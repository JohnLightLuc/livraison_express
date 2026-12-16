import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../repositories/document_photo_repository.dart';
import 'pick_photo_params.dart';

/// Prend ou choisit la photo d'un document ; `null` si l'utilisateur annule.
@injectable
class PickDocumentPhotoUseCase implements UseCase<String?, PickPhotoParams> {
  /// Crée le cas d'usage.
  const PickDocumentPhotoUseCase(this._repository);

  final DocumentPhotoRepository _repository;

  @override
  Future<Result<String?>> call(PickPhotoParams params) =>
      _repository.pick(source: params.source, frontCamera: params.frontCamera);
}
