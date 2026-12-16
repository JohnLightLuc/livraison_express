import 'text_match_model.dart';

/// Suggestion de lieu telle que renvoyée par l'API.
final class PlaceSuggestionModel {
  /// Crée un modèle de suggestion.
  const PlaceSuggestionModel({
    required this.id,
    required this.title,
    required this.subtitle,
    this.distanceMeters,
    this.matches = const [],
    this.kindCode = 'place',
  });

  /// Identifiant.
  final String id;

  /// Nom du lieu.
  final String title;

  /// Commune ou quartier.
  final String subtitle;

  /// Distance à vol d'oiseau depuis la référence, en mètres.
  final int? distanceMeters;

  /// Portions du titre qui correspondent à la recherche.
  final List<TextMatchModel> matches;

  /// Code de la catégorie du lieu.
  final String kindCode;
}
