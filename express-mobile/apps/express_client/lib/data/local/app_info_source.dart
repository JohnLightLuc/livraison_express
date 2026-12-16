/// Source des informations de l'application installée.
abstract interface class AppInfoSource {
  /// Numéro de version et de build.
  Future<({String version, String build})> read();
}
