import 'package:equatable/equatable.dart';

import 'delivery_mode.dart';

/// Commande enregistrée, en attente d'offres de livreurs.
final class PlacedOrder extends Equatable {
  /// Crée une commande enregistrée.
  const PlacedOrder({
    required this.id,
    required this.price,
    required this.mode,
  });

  /// Identifiant serveur.
  final String id;

  /// Prix proposé, en FCFA.
  final int price;

  /// Mode de livraison.
  final DeliveryMode mode;

  @override
  List<Object?> get props => [id, price, mode];
}
