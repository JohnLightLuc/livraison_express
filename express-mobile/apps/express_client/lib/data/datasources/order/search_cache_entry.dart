import '../../models/order/place_suggestion_model.dart';

/// Résultats d'une recherche gardés en mémoire, avec leur date.
class SearchCacheEntry {
  /// Crée une entrée de cache.
  const SearchCacheEntry(this.results, this.at);

  /// Suggestions obtenues.
  final List<PlaceSuggestionModel> results;

  /// Moment de la recherche.
  final DateTime at;
}
