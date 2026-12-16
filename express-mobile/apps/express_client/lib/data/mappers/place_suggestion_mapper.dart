import '../../domain/entities/order/place_suggestion.dart';
import '../models/order/place_suggestion_model.dart';

/// Convertit [PlaceSuggestionModel] en [PlaceSuggestion].
abstract final class PlaceSuggestionMapper {
  /// Entité métier.
  static PlaceSuggestion toEntity(PlaceSuggestionModel model) =>
      PlaceSuggestion(
        id: model.id,
        title: model.title,
        subtitle: model.subtitle,
      );
}
