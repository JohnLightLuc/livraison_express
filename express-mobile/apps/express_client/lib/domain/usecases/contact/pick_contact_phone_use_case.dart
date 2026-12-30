import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../repositories/contact_repository.dart';

/// Fait choisir un numéro dans le répertoire du téléphone.
@injectable
class PickContactPhoneUseCase implements UseCase<String?, NoParams> {
  /// Crée le cas d'usage.
  const PickContactPhoneUseCase(this._repository);

  final ContactRepository _repository;

  @override
  Future<Result<String?>> call(NoParams params) => _repository.pickPhone();
}
