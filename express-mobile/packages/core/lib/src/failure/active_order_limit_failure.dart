part of 'failure.dart';

/// Nouvelle commande refusée : le client a déjà le nombre maximal de courses en cours.
final class ActiveOrderLimitFailure extends Failure {
  /// Crée l'échec.
  const ActiveOrderLimitFailure([super.message]);
}
