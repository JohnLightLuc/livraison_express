import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Préférences de l'appareil, chargées avant le démarrage de l'app.
@module
abstract class PreferencesModule {
  /// Instance partagée de `SharedPreferences`.
  @preResolve
  Future<SharedPreferences> get preferences => SharedPreferences.getInstance();
}
