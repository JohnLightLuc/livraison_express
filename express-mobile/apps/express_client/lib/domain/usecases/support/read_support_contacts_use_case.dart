import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../entities/support/support_contacts.dart';
import '../../repositories/support_repository.dart';

/// Lit les coordonnées de l'équipe Express.
@injectable
class ReadSupportContactsUseCase implements UseCase<SupportContacts, NoParams> {
  /// Crée le cas d'usage.
  const ReadSupportContactsUseCase(this._repository);

  final SupportRepository _repository;

  @override
  Future<Result<SupportContacts>> call(NoParams params) =>
      _repository.readContacts();
}
