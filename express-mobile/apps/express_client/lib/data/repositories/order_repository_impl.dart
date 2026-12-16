import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/order/order_draft.dart';
import '../../domain/entities/order/place.dart';
import '../../domain/entities/order/place_suggestion.dart';
import '../../domain/entities/order/placed_order.dart';
import '../../domain/entities/order/route_quote.dart';
import '../../domain/repositories/order_repository.dart';
import '../datasources/auth/network_exception.dart';
import '../datasources/order/order_remote_data_source.dart';
import '../mappers/place_mapper.dart';
import '../mappers/place_suggestion_mapper.dart';
import '../mappers/placed_order_mapper.dart';
import '../mappers/quote_mapper.dart';
import '../models/order/place_model.dart';

/// Implémentation de [OrderRepository] : convertit les exceptions en [Failure].
@LazySingleton(as: OrderRepository)
class OrderRepositoryImpl implements OrderRepository {
  /// Crée le repository.
  const OrderRepositoryImpl(this._remote);

  final OrderRemoteDataSource _remote;

  @override
  Future<Result<List<PlaceSuggestion>>> searchPlaces(String query) =>
      _guard(() async {
        final models = await _remote.searchPlaces(query);
        return models.map(PlaceSuggestionMapper.toEntity).toList();
      });

  @override
  Future<Result<Place>> resolvePlace(PlaceSuggestion suggestion) => _guard(
    () async => PlaceMapper.toEntity(await _remote.resolvePlace(suggestion.id)),
  );

  @override
  Future<Result<RouteQuote>> quote({
    required Place pickup,
    required Place dropoff,
  }) => _guard(() async {
    final model = await _remote.quote(
      pickup: _model(pickup),
      dropoff: _model(dropoff),
    );
    return QuoteMapper.toEntity(model);
  });

  @override
  Future<Result<PlacedOrder>> placeOrder(OrderDraft draft) => _guard(() async {
    final model = await _remote.placeOrder(
      pickupId: draft.pickup.id,
      dropoffId: draft.dropoff.id,
      modeCode: draft.mode.code,
      needsInsulatedBag: draft.needsInsulatedBag,
      recipientPhone: draft.recipientPhone,
      price: draft.price,
    );
    return PlacedOrderMapper.toEntity(model);
  });

  PlaceModel _model(Place place) => PlaceModel(
    id: place.id,
    name: place.name,
    area: place.area,
    latitude: place.latitude,
    longitude: place.longitude,
  );

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } on NetworkException {
      return const ErrorResult(NetworkFailure());
    } catch (_) {
      return const ErrorResult(UnknownFailure());
    }
  }
}
