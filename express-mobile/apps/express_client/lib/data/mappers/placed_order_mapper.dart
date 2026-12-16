import '../../domain/entities/order/delivery_mode.dart';
import '../../domain/entities/order/placed_order.dart';
import '../models/order/placed_order_model.dart';

/// Convertit [PlacedOrderModel] en [PlacedOrder].
abstract final class PlacedOrderMapper {
  /// Entité métier ; un mode inconnu retombe sur [DeliveryMode.standard].
  static PlacedOrder toEntity(PlacedOrderModel model) => PlacedOrder(
    id: model.id,
    price: model.price,
    mode: DeliveryMode.fromCode(model.modeCode) ?? DeliveryMode.standard,
  );
}
