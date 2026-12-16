import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../entities/order/place.dart';
import '../../repositories/order_repository.dart';

/// Position actuelle de l'utilisateur, proposée comme lieu de retrait par défaut.
@injectable
class GetCurrentPlaceUseCase implements UseCase<Place?, NoParams> {
  /// Crée le cas d'usage.
  const GetCurrentPlaceUseCase(this._repository);

  final OrderRepository _repository;

  @override
  Future<Result<Place?>> call(NoParams params) => _repository.currentPlace();
}
