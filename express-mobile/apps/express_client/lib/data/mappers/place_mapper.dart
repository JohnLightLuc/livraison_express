import '../../domain/entities/order/place.dart';
import '../models/order/place_model.dart';

/// Convertit [PlaceModel] en [Place].
abstract final class PlaceMapper {
  /// Entité métier.
  static Place toEntity(PlaceModel model) => Place(
    id: model.id,
    name: model.name,
    area: model.area,
    latitude: model.latitude,
    longitude: model.longitude,
  );
}
