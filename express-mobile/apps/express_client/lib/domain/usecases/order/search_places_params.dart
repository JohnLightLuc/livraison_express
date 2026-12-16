import 'package:equatable/equatable.dart';

import '../../entities/order/geo_point.dart';

/// Paramètres de recherche d'un lieu.
final class SearchPlacesParams extends Equatable {
  /// Crée les paramètres.
  const SearchPlacesParams({required this.query, this.origin});

  /// Texte saisi.
  final String query;

  /// Position de référence pour les distances.
  final GeoPoint? origin;

  @override
  List<Object?> get props => [query, origin];
}
