/// Suggestion de lieu telle que renvoyée par l'API.
final class PlaceSuggestionModel {
  /// Crée un modèle de suggestion.
  const PlaceSuggestionModel({
    required this.id,
    required this.title,
    required this.subtitle,
  });

  /// Identifiant.
  final String id;

  /// Nom du lieu.
  final String title;

  /// Commune ou quartier.
  final String subtitle;
}
