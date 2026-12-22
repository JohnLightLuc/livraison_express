import 'package:equatable/equatable.dart';

import 'geo_point.dart';

/// Demande de course proposée à un livreur.
final class JobRequest extends Equatable {
  /// Crée une demande.
  const JobRequest({
    required this.id,
    required this.pickupName,
    required this.dropoffName,
    required this.pickup,
    required this.dropoff,
    required this.distanceKm,
    required this.durationMinutes,
    required this.clientPrice,
    required this.needsInsulatedBag,
    required this.expiresInSeconds,
    this.serverMinPrice,
    this.serverMaxPrice,
    this.step = priceStep,
    this.path = const [],
  });

  /// Tracé routier du retrait à la livraison (vide si inconnu).
  final List<GeoPoint> path;

  /// Identifiant.
  final String id;

  /// Nom du lieu de retrait.
  final String pickupName;

  /// Nom du lieu de livraison.
  final String dropoffName;

  /// Position du retrait.
  final GeoPoint pickup;

  /// Position de la livraison.
  final GeoPoint dropoff;

  /// Distance du trajet de livraison, en km.
  final double distanceKm;

  /// Durée estimée, en minutes.
  final int durationMinutes;

  /// Prix proposé par le client, en FCFA.
  final int clientPrice;

  /// Vrai si un sac isotherme est requis.
  final bool needsInsulatedBag;

  /// Délai pour répondre, en secondes.
  final int expiresInSeconds;

  /// Prix minimum fixé par le serveur, le cas échéant.
  final int? serverMinPrice;

  /// Prix maximum fixé par le serveur, le cas échéant.
  final int? serverMaxPrice;

  /// Pas de variation du prix.
  final int step;

  /// Pas des contre-offres, en FCFA.
  static const int priceStep = 50;

  /// Contre-offre minimale : le prix du client.
  int get minPrice => serverMinPrice ?? clientPrice;

  /// Contre-offre maximale : 150 % du prix du client, arrondi au pas.
  int get maxPrice =>
      serverMaxPrice ?? (clientPrice * 1.5 / priceStep).round() * priceStep;

  @override
  List<Object?> get props => [
    id,
    pickupName,
    dropoffName,
    pickup,
    dropoff,
    distanceKm,
    durationMinutes,
    clientPrice,
    needsInsulatedBag,
    expiresInSeconds,
    serverMinPrice,
    serverMaxPrice,
    step,
    path,
  ];
}
