import 'dart:async';

import 'package:injectable/injectable.dart';

/// Signale qu'une session a été refusée par le serveur (jeton révoqué ou expiré).
///
/// L'intercepteur HTTP le déclenche sur un 401 ; le repository d'authentification
/// ferme alors la session, ce qui renvoie l'utilisateur à la connexion.
@lazySingleton
class SessionGuard {
  final StreamController<void> _expired = StreamController<void>.broadcast();

  /// Sessions refusées par le serveur.
  Stream<void> get expired => _expired.stream;

  /// Signale une session refusée.
  void expire() => _expired.add(null);
}
