import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/order/geo_point.dart';
import '../../domain/entities/order/order_draft.dart';
import '../../domain/entities/order/place.dart';
import '../../domain/entities/order/place_suggestion.dart';
import '../../domain/entities/order/placed_order.dart';
import '../../domain/entities/order/route_quote.dart';
import '../../domain/repositories/order_repository.dart';
import '../datasources/auth/network_exception.dart';
import '../datasources/order/active_order_limit_exception.dart';
import '../datasources/order/location_data_source.dart';
import '../datasources/order/order_remote_data_source.dart';
import '../mappers/place_mapper.dart';
import '../mappers/place_suggestion_mapper.dart';
import '../mappers/placed_order_mapper.dart';
import '../mappers/quote_mapper.dart';
import '../models/order/geo_point_model.dart';
import '../models/order/place_model.dart';

/// Implémentation de [OrderRepository] : convertit les exceptions en [Failure].
@LazySingleton(as: OrderRepository)
class OrderRepositoryImpl implements OrderRepository {
  /// Crée le repository.
  const OrderRepositoryImpl(this._remote, this._location);

  final OrderRemoteDataSource _remote;
  final LocationDataSource _location;

  @override
  Future<Result<List<PlaceSuggestion>>> searchPlaces(
    String query, {
    GeoPoint? origin,
  }) => _guard(() async {
    final models = await _remote.searchPlaces(
      query,
      origin: origin == null
          ? null
          : GeoPointModel(origin.latitude, origin.longitude),
    );
    return models.map(PlaceSuggestionMapper.toEntity).toList();
  });

  @override
  Future<Result<Place?>> currentPlace() async {
    try {
      final model = await _location.currentPlace();
      return Success(model == null ? null : PlaceMapper.toEntity(model));
    } catch (_) {
      // Position indisponible (délai, GPS coupé) : on laisse l'utilisateur saisir le départ.
      return const Success(null);
    }
  }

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
      quoteId: draft.quoteId,
      pickupAddress: _address(draft.pickup),
      dropoffAddress: _address(draft.dropoff),
      modeCode: draft.mode.code,
      needsInsulatedBag: draft.needsInsulatedBag,
      recipientPhone: draft.recipientPhone,
      price: draft.price,
    );
    return PlacedOrderMapper.toEntity(model);
  });

  String _address(Place place) =>
      place.area.isEmpty ? place.name : '${place.name}, ${place.area}';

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
    } on ActiveOrderLimitException {
      return const ErrorResult(ActiveOrderLimitFailure());
    } catch (_) {
      return const ErrorResult(UnknownFailure());
    }
  }
}
