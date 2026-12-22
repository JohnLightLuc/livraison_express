import 'package:equatable/equatable.dart';

import 'job_settlement.dart';
import 'job_stage.dart';

/// Avancement d'une course après une action du livreur.
final class JobProgress extends Equatable {
  /// Crée un avancement ; [settlement] n'existe qu'à la livraison.
  const JobProgress({
    required this.stage,
    this.settlement,
    this.requiresCode = false,
    this.requiresPhoto = false,
  });

  /// Nouvelle étape.
  final JobStage stage;

  /// Décompte final, à la livraison.
  final JobSettlement? settlement;

  /// Vrai si la livraison exige le code du destinataire.
  final bool requiresCode;

  /// Vrai si la livraison exige une photo du colis.
  final bool requiresPhoto;

  @override
  List<Object?> get props => [stage, settlement, requiresCode, requiresPhoto];
}
