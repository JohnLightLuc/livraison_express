part of 'failure.dart';

/// La course a été fermée par le serveur : annulée par l'autre partie ou expirée.
final class RideClosedFailure extends Failure {
  /// Crée l'échec.
  const RideClosedFailure([super.message]);
}
