/// Avancement d'une course tel que renvoyé par l'API.
final class JobProgressModel {
  /// Crée un modèle d'avancement.
  const JobProgressModel({
    required this.stageCode,
    this.cashCollected,
    this.commission,
    this.requiresCode = false,
    this.requiresPhoto = false,
  });

  /// Code de l'étape.
  final String stageCode;

  /// Espèces encaissées (à la livraison).
  final int? cashCollected;

  /// Frais prélevés sur le crédit (à la livraison).
  final int? commission;

  /// Vrai si la livraison exige le code du destinataire.
  final bool requiresCode;

  /// Vrai si la livraison exige une photo du colis.
  final bool requiresPhoto;
}
