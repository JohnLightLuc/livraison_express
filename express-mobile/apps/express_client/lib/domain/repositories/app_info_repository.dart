import 'package:core/core.dart';

import '../entities/settings/app_version.dart';

/// Informations sur l'application installée.
abstract interface class AppInfoRepository {
  /// Version et build installés.
  Future<Result<AppVersion>> readVersion();
}
