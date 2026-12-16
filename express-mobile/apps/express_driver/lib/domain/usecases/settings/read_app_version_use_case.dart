import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../entities/settings/app_version.dart';
import '../../repositories/app_info_repository.dart';

/// Lit la version installée de l'application.
@injectable
class ReadAppVersionUseCase implements UseCase<AppVersion, NoParams> {
  /// Crée le cas d'usage.
  const ReadAppVersionUseCase(this._repository);

  final AppInfoRepository _repository;

  @override
  Future<Result<AppVersion>> call(NoParams params) => _repository.readVersion();
}
