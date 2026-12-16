import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../entities/support/support_channel.dart';
import '../../repositories/support_repository.dart';

/// Contacte l'équipe Express par le moyen choisi.
@injectable
class OpenSupportChannelUseCase implements UseCase<void, SupportChannel> {
  /// Crée le cas d'usage.
  const OpenSupportChannelUseCase(this._repository);

  final SupportRepository _repository;

  @override
  Future<Result<void>> call(SupportChannel params) => _repository.open(params);
}
