/// Document du livreur tel que renvoyé par l'API.
final class DriverDocumentModel {
  /// Crée un modèle de document.
  const DriverDocumentModel({
    required this.typeCode,
    required this.statusCode,
    this.rejectionReason,
  });

  /// Code du document (`identity`, `license`…).
  final String typeCode;

  /// Code du statut (`pending`, `approved`, `rejected`).
  final String statusCode;

  /// Motif du refus.
  final String? rejectionReason;

  /// Document lu dans une réponse de l'API ou dans le stockage local.
  factory DriverDocumentModel.fromJson(Map<String, dynamic> json) =>
      DriverDocumentModel(
        typeCode: '${json['type']}',
        statusCode: '${json['status']}',
        rejectionReason: json['rejection_reason'] as String?,
      );

  /// Forme enregistrée dans le stockage local.
  Map<String, dynamic> toJson() => {
    'type': typeCode,
    'status': statusCode,
    'rejection_reason': rejectionReason,
  };
}
