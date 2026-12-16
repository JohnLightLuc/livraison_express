import 'package:equatable/equatable.dart';

import 'ride_vehicle.dart';

/// Offre d'un livreur pour une commande (son prix peut différer de celui du client).
final class DriverOffer extends Equatable {
  /// Crée une offre.
  const DriverOffer({
    required this.id,
    required this.driverName,
    required this.rating,
    required this.vehicle,
    required this.etaMinutes,
    required this.price,
  });

  /// Identifiant.
  final String id;

  /// Prénom et initiale du livreur.
  final String driverName;

  /// Note moyenne sur 5.
  final double rating;

  /// Véhicule.
  final RideVehicle vehicle;

  /// Minutes avant l'arrivée au retrait.
  final int etaMinutes;

  /// Prix demandé, en FCFA.
  final int price;

  /// Initiales pour l'avatar.
  String get initials {
    final parts = driverName.split(' ').where((p) => p.isNotEmpty).toList();
    return parts.take(2).map((p) => p[0]).join().toUpperCase();
  }

  @override
  List<Object?> get props => [
    id,
    driverName,
    rating,
    vehicle,
    etaMinutes,
    price,
  ];
}
