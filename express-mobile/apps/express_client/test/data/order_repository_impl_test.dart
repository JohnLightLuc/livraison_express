import 'package:core/core.dart';
import 'package:express_client/data/datasources/auth/network_exception.dart';
import 'package:express_client/data/datasources/order/location_data_source.dart';
import 'package:express_client/data/datasources/order/mock_order_remote_data_source.dart';
import 'package:express_client/data/datasources/order/order_remote_data_source.dart';
import 'package:express_client/data/models/order/place_model.dart';
import 'package:express_client/data/models/order/place_suggestion_model.dart';
import 'package:express_client/data/repositories/order_repository_impl.dart';
import 'package:express_client/domain/entities/order/place_suggestion.dart';
import 'package:express_client/domain/entities/order/route_quote.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRemote extends Mock implements OrderRemoteDataSource {}

class FakeLocation implements LocationDataSource {
  @override
  Future<PlaceModel?> currentPlace() async => null;
}

void main() {
  test('searchPlaces convertit les modèles en entités', () async {
    final remote = MockRemote();
    when(
      () => remote.searchPlaces('co', origin: any(named: 'origin')),
    ).thenAnswer(
      (_) async => const [
        PlaceSuggestionModel(id: 'a', title: 'Cocody', subtitle: 'Abidjan'),
      ],
    );
    final result = await OrderRepositoryImpl(
      remote,
      FakeLocation(),
    ).searchPlaces('co');
    expect(
      (result as Success<List<PlaceSuggestion>>).value.single.title,
      'Cocody',
    );
  });

  test('erreur réseau devient NetworkFailure, autre UnknownFailure', () async {
    final remote = MockRemote();
    final repo = OrderRepositoryImpl(remote, FakeLocation());
    when(
      () => remote.searchPlaces(any(), origin: any(named: 'origin')),
    ).thenThrow(const NetworkException());
    expect(
      await repo.searchPlaces(''),
      const ErrorResult<dynamic>(NetworkFailure()),
    );
    when(
      () => remote.searchPlaces(any(), origin: any(named: 'origin')),
    ).thenThrow(StateError('x'));
    expect(
      await repo.searchPlaces(''),
      const ErrorResult<dynamic>(UnknownFailure()),
    );
  });

  test(
    'le simulacre estime un trajet Angré → Plateau de façon cohérente',
    () async {
      final remote = MockOrderRemoteDataSource();
      final angre = await remote.resolvePlace('static:angre');
      final plateau = await remote.resolvePlace('static:plateau');
      final quote = await remote.quote(pickup: angre, dropoff: plateau);
      expect(quote.distanceKm, inInclusiveRange(10, 16));
      expect(quote.standardPrice % 50, 0);
      expect(quote.standardPrice, greaterThan(1000));
      expect(
        const RouteQuote(
          distanceKm: 1,
          durationMinutes: 1,
          standardPrice: 1,
        ).standardPrice,
        1,
      );
    },
  );
}
