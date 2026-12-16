import 'package:equatable/equatable.dart';

/// Position géographique.
final class GeoPoint extends Equatable {
  /// Crée une position.
  const GeoPoint(this.latitude, this.longitude);

  /// Latitude.
  final double latitude;

  /// Longitude.
  final double longitude;

  @override
  List<Object?> get props => [latitude, longitude];
}
