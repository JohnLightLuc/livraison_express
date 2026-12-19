import 'package:equatable/equatable.dart';

import 'history_status.dart';

/// Course de l'historique.
final class PastRide extends Equatable {
  /// Crée une course.
  const PastRide({
    required this.id,
    required this.status,
    required this.pickupName,
    required this.dropoffName,
    required this.price,
    required this.createdAt,
    this.counterpartName,
    this.myRating,
  });

  /// Identifiant.
  final String id;

  /// Statut.
  final HistoryStatus status;

  /// Lieu de retrait.
  final String pickupName;

  /// Lieu de livraison.
  final String dropoffName;

  /// Prix convenu (ou proposé, sans livreur choisi), en FCFA.
  final int price;

  /// Date de la commande.
  final DateTime createdAt;

  /// Livreur de la course, s'il est connu.
  final String? counterpartName;

  /// Note donnée après la livraison, de 1 à 5.
  final int? myRating;

  @override
  List<Object?> get props => [
    id,
    status,
    pickupName,
    dropoffName,
    price,
    createdAt,
    counterpartName,
    myRating,
  ];
}
