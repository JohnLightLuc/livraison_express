import 'package:equatable/equatable.dart';

/// Lieu de retrait ou de livraison.
final class Place extends Equatable {
  /// Crée un lieu.
  const Place({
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

  @override
  List<Object?> get props => [id, name, area, latitude, longitude];
}
