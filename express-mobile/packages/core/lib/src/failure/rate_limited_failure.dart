part of 'failure.dart';

/// Trop de tentatives.
final class RateLimitedFailure extends Failure {
  /// Crée l'échec.
  const RateLimitedFailure([super.message]);
}
