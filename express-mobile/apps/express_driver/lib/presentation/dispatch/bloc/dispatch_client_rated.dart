part of 'dispatch_event.dart';

/// Le livreur choisit la note du client, de 1 à 5.
final class DispatchClientRated extends DispatchEvent {
  /// Crée l'événement.
  const DispatchClientRated(this.score);

  /// Note choisie.
  final int score;

  @override
  List<Object?> get props => [score];
}
