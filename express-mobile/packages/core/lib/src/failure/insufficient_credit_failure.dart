part of 'failure.dart';

/// Le crédit du livreur est trop bas pour recevoir des courses.
final class InsufficientCreditFailure extends Failure {
  /// Crée l'échec.
  const InsufficientCreditFailure([super.message]);
}
