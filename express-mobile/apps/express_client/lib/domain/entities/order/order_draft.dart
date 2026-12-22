import 'package:equatable/equatable.dart';

import 'delivery_mode.dart';
import 'place.dart';

/// Commande prête à être envoyée.
final class OrderDraft extends Equatable {
  /// Crée une commande.
  const OrderDraft({
    required this.pickup,
    required this.dropoff,
    required this.mode,
    required this.needsInsulatedBag,
    required this.recipientPhone,
    required this.price,
    this.quoteId = '',
  });

  /// Lieu de retrait.
  final Place pickup;

  /// Lieu de livraison.
  final Place dropoff;

  /// Mode de livraison.
  final DeliveryMode mode;

  /// Vrai si la livraison exige un sac isotherme.
  final bool needsInsulatedBag;

  /// Numéro du destinataire (10 chiffres).
  final String recipientPhone;

  /// Prix proposé, en FCFA.
  final int price;

  /// Devis du serveur sur lequel repose la commande (vide avec les simulacres).
  final String quoteId;

  @override
  List<Object?> get props => [
    pickup,
    dropoff,
    mode,
    needsInsulatedBag,
    recipientPhone,
    price,
    quoteId,
  ];
}
