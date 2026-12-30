/// Recharge payée en ligne, telle que décrite par le serveur.
class PaymentModel {
  /// Crée le modèle.
  const PaymentModel({required this.id, required this.status, this.pageUrl});

  /// Lit la réponse du serveur.
  factory PaymentModel.fromJson(Map<String, dynamic> json) => PaymentModel(
    id: json['id'] as String,
    status: json['status'] as String?,
    pageUrl: json['checkout_url'] as String?,
  );

  /// Identifiant.
  final String id;

  /// Code de l'état.
  final String? status;

  /// Page où payer, seulement à la création.
  final String? pageUrl;
}
