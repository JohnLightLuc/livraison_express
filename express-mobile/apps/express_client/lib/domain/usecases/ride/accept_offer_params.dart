import 'package:equatable/equatable.dart';

/// Paramètres d'acceptation d'une offre.
final class AcceptOfferParams extends Equatable {
  /// Crée les paramètres.
  const AcceptOfferParams({required this.orderId, required this.offerId});

  /// Commande.
  final String orderId;

  /// Offre acceptée.
  final String offerId;

  @override
  List<Object?> get props => [orderId, offerId];
}
