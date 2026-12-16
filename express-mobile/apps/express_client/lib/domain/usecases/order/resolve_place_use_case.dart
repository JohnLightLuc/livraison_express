import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../entities/order/place.dart';
import '../../entities/order/place_suggestion.dart';
import '../../repositories/order_repository.dart';

/// Localise (coordonnées) un lieu choisi dans les suggestions.
@injectable
class ResolvePlaceUseCase implements UseCase<Place, PlaceSuggestion> {
  /// Crée le cas d'usage.
  const ResolvePlaceUseCase(this._repository);

  final OrderRepository _repository;

  @override
  Future<Result<Place>> call(PlaceSuggestion params) =>
      _repository.resolvePlace(params);
}
