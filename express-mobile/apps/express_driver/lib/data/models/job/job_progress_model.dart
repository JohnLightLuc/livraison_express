/// Avancement d'une course tel que renvoyé par l'API.
final class JobProgressModel {
  /// Crée un modèle d'avancement.
  const JobProgressModel({
    required this.stageCode,
    this.cashCollected,
    this.commission,
  });

  /// Code de l'étape.
  final String stageCode;

  /// Espèces encaissées (à la livraison).
  final int? cashCollected;

  /// Frais prélevés sur le crédit (à la livraison).
  final int? commission;
}
