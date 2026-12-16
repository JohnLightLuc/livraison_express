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
  });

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
}
