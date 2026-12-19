import 'geo_point_model.dart';

/// Demande de course telle que renvoyée par l'API.
final class JobRequestModel {
  /// Crée un modèle de demande.
  const JobRequestModel({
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
    this.minPrice,
    this.maxPrice,
    this.priceStep,
    this.path = const [],
  });

  /// Tracé routier du retrait à la livraison (vide si inconnu).
  final List<GeoPointModel> path;

  /// Identifiant.
  final String id;

  /// Nom du retrait.
  final String pickupName;

  /// Nom de la livraison.
  final String dropoffName;

  /// Position du retrait.
  final GeoPointModel pickup;

  /// Position de la livraison.
  final GeoPointModel dropoff;

  /// Distance, en km.
  final double distanceKm;

  /// Durée, en minutes.
  final int durationMinutes;

  /// Prix proposé par le client.
  final int clientPrice;

  /// Sac isotherme requis.
  final bool needsInsulatedBag;

  /// Délai de réponse, en secondes.
  final int expiresInSeconds;

  /// Prix minimum accepté par le serveur (absent avec les simulacres).
  final int? minPrice;

  /// Prix maximum accepté par le serveur (absent avec les simulacres).
  final int? maxPrice;

  /// Pas de variation du prix, fixé par le serveur (absent avec les simulacres).
  final int? priceStep;
}
