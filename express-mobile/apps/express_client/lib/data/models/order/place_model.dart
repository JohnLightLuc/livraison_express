/// Lieu tel que renvoyé par l'API (ou son simulacre).
final class PlaceModel {
  /// Crée un modèle de lieu.
  const PlaceModel({
    required this.id,
    required this.name,
    required this.area,
    required this.latitude,
    required this.longitude,
  });

  /// Identifiant.
  final String id;

  /// Nom du lieu.
  final String name;

  /// Commune ou quartier.
  final String area;

  /// Latitude.
  final double latitude;

  /// Longitude.
  final double longitude;
}
