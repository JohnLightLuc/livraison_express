import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../entities/order/route_quote.dart';
import '../../repositories/order_repository.dart';
import 'get_quote_params.dart';

/// Estime distance, durée et prix standard d'un trajet.
@injectable
class GetQuoteUseCase implements UseCase<RouteQuote, GetQuoteParams> {
  /// Crée le cas d'usage.
  const GetQuoteUseCase(this._repository);

  final OrderRepository _repository;

  @override
  Future<Result<RouteQuote>> call(GetQuoteParams params) =>
      _repository.quote(pickup: params.pickup, dropoff: params.dropoff);
}
