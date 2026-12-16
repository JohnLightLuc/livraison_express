import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../entities/order/order_draft.dart';
import '../../entities/order/placed_order.dart';
import '../../repositories/order_repository.dart';

/// Envoie la commande aux livreurs.
@injectable
class PlaceOrderUseCase implements UseCase<PlacedOrder, OrderDraft> {
  /// Crée le cas d'usage.
  const PlaceOrderUseCase(this._repository);

  final OrderRepository _repository;

  @override
  Future<Result<PlacedOrder>> call(OrderDraft params) =>
      _repository.placeOrder(params);
}
