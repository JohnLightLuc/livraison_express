import 'package:equatable/equatable.dart';

/// Note [score] (1 à 5) donnée au livreur de la course [orderId].
final class RateDriverParams extends Equatable {
  /// Crée les paramètres.
  const RateDriverParams({required this.orderId, required this.score});

  /// Course livrée.
  final String orderId;

  /// Note, de 1 à 5.
  final int score;

  @override
  List<Object?> get props => [orderId, score];
}
