part of 'failure.dart';

/// Le client a choisi un autre livreur, ou n'a pas répondu à temps.
final class OfferNotChosenFailure extends Failure {
  /// Crée l'échec.
  const OfferNotChosenFailure([super.message]);
}
