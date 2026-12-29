import 'package:equatable/equatable.dart';

/// Preuve de livraison : code donné par le destinataire et photo du colis.
final class DeliveryProof extends Equatable {
  /// Crée la preuve ; chaque élément est facultatif.
  const DeliveryProof({this.code, this.photoPath});

  /// Code à 4 chiffres donné par le destinataire.
  final String? code;

  /// Fichier local de la photo du colis livré.
  final String? photoPath;

  @override
  List<Object?> get props => [code, photoPath];
}
