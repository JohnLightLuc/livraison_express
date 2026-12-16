import 'package:equatable/equatable.dart';

import '../../entities/order/place.dart';

/// Paramètres d'estimation d'un trajet.
final class GetQuoteParams extends Equatable {
  /// Crée les paramètres.
  const GetQuoteParams({required this.pickup, required this.dropoff});

  /// Lieu de retrait.
  final Place pickup;

  /// Lieu de livraison.
  final Place dropoff;

  @override
  List<Object?> get props => [pickup, dropoff];
}
