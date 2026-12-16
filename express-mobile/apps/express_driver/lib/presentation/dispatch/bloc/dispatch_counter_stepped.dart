part of 'dispatch_event.dart';

/// La contre-offre monte (+1) ou descend (-1) d'un pas.
final class DispatchCounterStepped extends DispatchEvent {
  /// Crée l'événement.
  const DispatchCounterStepped(this.steps);

  /// Valeur de steps.
  final int steps;

  @override
  List<Object?> get props => [steps];
}
