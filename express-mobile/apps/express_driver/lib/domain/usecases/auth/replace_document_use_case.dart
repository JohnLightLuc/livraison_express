import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../entities/auth/account.dart';
import '../../entities/auth/document_replacement.dart';
import '../../repositories/auth_repository.dart';

/// Renvoie un document refusé par Express.
@injectable
class ReplaceDocumentUseCase implements UseCase<Account, DocumentReplacement> {
  /// Crée le cas d'usage.
  const ReplaceDocumentUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Result<Account>> call(DocumentReplacement params) =>
      _repository.replaceDocument(params);
}
