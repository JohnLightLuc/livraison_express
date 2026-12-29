import 'package:injectable/injectable.dart';

import 'device_remote_data_source.dart';

/// Sans serveur : rien à enregistrer.
@lazySingleton
class MockDeviceRemoteDataSource implements DeviceRemoteDataSource {
  /// Crée la source.
  const MockDeviceRemoteDataSource();

  @override
  Future<void> register({
    required String token,
    required String platform,
  }) async {}

  @override
  Future<void> unregister(String token) async {}
}
