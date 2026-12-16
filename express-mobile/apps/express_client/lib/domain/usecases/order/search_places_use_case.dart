import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../entities/order/place_suggestion.dart';
import '../../repositories/order_repository.dart';

/// Cherche des lieux par nom.
@injectable
class SearchPlacesUseCase implements UseCase<List<PlaceSuggestion>, String> {
  /// Crée le cas d'usage.
  const SearchPlacesUseCase(this._repository);

  final OrderRepository _repository;

  @override
  Future<Result<List<PlaceSuggestion>>> call(String params) =>
      _repository.searchPlaces(params.trim());
}
