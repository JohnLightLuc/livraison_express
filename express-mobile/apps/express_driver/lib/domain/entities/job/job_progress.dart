import 'package:equatable/equatable.dart';

import 'job_settlement.dart';
import 'job_stage.dart';

/// Avancement d'une course après une action du livreur.
final class JobProgress extends Equatable {
  /// Crée un avancement ; [settlement] n'existe qu'à la livraison.
  const JobProgress({required this.stage, this.settlement});

  /// Nouvelle étape.
  final JobStage stage;

  /// Décompte final, à la livraison.
  final JobSettlement? settlement;

  @override
  List<Object?> get props => [stage, settlement];
}
