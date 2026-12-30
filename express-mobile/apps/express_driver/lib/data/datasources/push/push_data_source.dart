/// Service de notifications du téléphone (autorisation et jeton).
abstract interface class PushDataSource {
  /// `android` ou `ios`.
  String get platform;

  /// Nouveau jeton quand le service le remplace.
  Stream<String> get tokenRefreshes;

  /// Demande l'autorisation et renvoie le jeton ; `null` si l'utilisateur refuse.
  Future<String?> start();

  /// Oublie le jeton.
  Future<void> stop();

  /// Données des messages reçus au premier plan.
  Stream<Map<String, String>> get received;

  /// Données des notifications touchées (application en arrière-plan ou fermée).
  Stream<Map<String, String>> get opened;
}
