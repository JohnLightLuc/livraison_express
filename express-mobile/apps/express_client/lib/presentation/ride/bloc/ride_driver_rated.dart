part of 'ride_event.dart';

/// Le client choisit la note du livreur, de 1 à 5.
final class RideDriverRated extends RideEvent {
  /// Crée l'événement.
  const RideDriverRated(this.score);

  /// Note choisie.
  final int score;

  @override
  List<Object?> get props => [score];
}
