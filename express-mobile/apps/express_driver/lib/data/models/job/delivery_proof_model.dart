/// Preuve de livraison envoyée au serveur.
final class DeliveryProofModel {
  /// Crée la preuve ; chaque élément est facultatif côté application.
  const DeliveryProofModel({this.code, this.photoPath});

  /// Code à 4 chiffres donné par le destinataire.
  final String? code;

  /// Fichier local de la photo du colis livré.
  final String? photoPath;
}
