import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/settings/app_version.dart';
import '../../domain/repositories/app_info_repository.dart';
import '../local/app_info_source.dart';

/// Implémentation de [AppInfoRepository] : convertit les échecs en [Failure].
@LazySingleton(as: AppInfoRepository)
class AppInfoRepositoryImpl implements AppInfoRepository {
  /// Crée le repository.
  const AppInfoRepositoryImpl(this._source);

  final AppInfoSource _source;

  @override
  Future<Result<AppVersion>> readVersion() async {
    try {
      final info = await _source.read();
      return Success(AppVersion(name: info.version, build: info.build));
    } catch (_) {
      return const ErrorResult(UnknownFailure());
    }
  }
}
