/// Téléphones enregistrés pour recevoir les notifications du compte.
abstract interface class DeviceRemoteDataSource {
  /// Enregistre [token] pour le compte connecté.
  Future<void> register({required String token, required String platform});

  /// Retire [token].
  Future<void> unregister(String token);
}
