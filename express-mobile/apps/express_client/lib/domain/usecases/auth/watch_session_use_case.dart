import 'package:injectable/injectable.dart';

import '../../entities/auth/account.dart';
import '../../repositories/auth_repository.dart';

/// Flux du compte courant ; `null` = déconnecté.
@injectable
class WatchSessionUseCase {
  /// Crée le cas d'usage.
  const WatchSessionUseCase(this._repository);

  final AuthRepository _repository;

  /// Écoute la session.
  Stream<Account?> call() => _repository.watchSession();
}
