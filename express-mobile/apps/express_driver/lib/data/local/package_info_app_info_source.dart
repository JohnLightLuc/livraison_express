import 'package:injectable/injectable.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'app_info_source.dart';

/// Version lue sur le paquet installé (plugin `package_info_plus`).
@LazySingleton(as: AppInfoSource)
class PackageInfoAppInfoSource implements AppInfoSource {
  /// Crée la source.
  const PackageInfoAppInfoSource();

  @override
  Future<({String version, String build})> read() async {
    final info = await PackageInfo.fromPlatform();
    return (version: info.version, build: info.buildNumber);
  }
}
