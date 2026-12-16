import 'package:equatable/equatable.dart';

/// Paramètres d'écoute des offres.
final class WatchOffersParams extends Equatable {
  /// Crée les paramètres.
  const WatchOffersParams({required this.orderId, required this.price});

  /// Commande suivie.
  final String orderId;

  /// Prix proposé par le client, en FCFA.
  final int price;

  @override
  List<Object?> get props => [orderId, price];
}
