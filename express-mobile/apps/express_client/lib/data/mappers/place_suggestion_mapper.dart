import '../../domain/entities/order/place_kind.dart';
import '../../domain/entities/order/place_suggestion.dart';
import '../../domain/entities/order/text_match.dart';
import '../models/order/place_suggestion_model.dart';

/// Convertit [PlaceSuggestionModel] en [PlaceSuggestion].
abstract final class PlaceSuggestionMapper {
  /// Entité métier ; une catégorie inconnue retombe sur [PlaceKind.place].
  static PlaceSuggestion toEntity(PlaceSuggestionModel model) =>
      PlaceSuggestion(
        id: model.id,
        title: model.title,
        subtitle: model.subtitle,
        distanceMeters: model.distanceMeters,
        matches: [
          for (final m in model.matches)
            TextMatch(offset: m.offset, length: m.length),
        ],
        kind: PlaceKind.fromCode(model.kindCode) ?? PlaceKind.place,
      );
}
