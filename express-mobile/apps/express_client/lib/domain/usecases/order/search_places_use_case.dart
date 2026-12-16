import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../entities/order/place_suggestion.dart';
import '../../repositories/order_repository.dart';
import 'search_places_params.dart';

/// Cherche des lieux par nom.
@injectable
class SearchPlacesUseCase
    implements UseCase<List<PlaceSuggestion>, SearchPlacesParams> {
  /// Crée le cas d'usage.
  const SearchPlacesUseCase(this._repository);

  final OrderRepository _repository;

  @override
  Future<Result<List<PlaceSuggestion>>> call(SearchPlacesParams params) =>
      _repository.searchPlaces(params.query.trim(), origin: params.origin);
}
