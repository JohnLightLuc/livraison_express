import 'package:core/core.dart';

/// Notifications push du compte connecté.
abstract interface class PushRepository {
  /// Demande l'autorisation et enregistre ce téléphone auprès du serveur.
  ///
  /// Un refus de l'utilisateur n'est pas un échec : le téléphone ne reçoit rien.
  Future<Result<void>> enable();

  /// Retire ce téléphone du serveur, avant la déconnexion.
  Future<Result<void>> disable();
}
