import 'package:equatable/equatable.dart';

/// Note [score] (1 à 5) donnée au client de la course [jobId].
final class RateClientParams extends Equatable {
  /// Crée les paramètres.
  const RateClientParams({required this.jobId, required this.score});

  /// Course livrée.
  final String jobId;

  /// Note, de 1 à 5.
  final int score;

  @override
  List<Object?> get props => [jobId, score];
}
