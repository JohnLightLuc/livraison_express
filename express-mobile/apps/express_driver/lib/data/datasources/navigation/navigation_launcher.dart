/// Ouverture d'une application de navigation.
abstract interface class NavigationLauncher {
  /// Lance la navigation jusqu'à ([latitude], [longitude]) ; `false` si
  /// aucune application ne peut l'ouvrir.
  Future<bool> navigate({required double latitude, required double longitude});
}
