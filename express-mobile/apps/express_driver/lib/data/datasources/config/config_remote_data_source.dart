import '../../models/config/driver_config_model.dart';

/// Réglages publics du serveur.
abstract interface class ConfigRemoteDataSource {
  /// Lit les réglages.
  Future<DriverConfigModel> read();
}
