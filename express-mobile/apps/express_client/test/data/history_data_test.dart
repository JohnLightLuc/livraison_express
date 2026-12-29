import 'package:core/core.dart';
import 'package:express_client/data/datasources/auth/network_exception.dart';
import 'package:express_client/data/datasources/history/api_history_remote_data_source.dart';
import 'package:express_client/data/datasources/history/history_remote_data_source.dart';
import 'package:express_client/data/datasources/history/mock_history_remote_data_source.dart';
import 'package:express_client/data/repositories/history_repository_impl.dart';
import 'package:express_client/domain/entities/history/history_status.dart';
import 'package:express_client/domain/entities/history/ride_history_page.dart';
import 'package:express_client/domain/repositories/history_repository.dart';
import 'package:express_client/domain/usecases/history/load_history_params.dart';
import 'package:express_client/domain/usecases/history/load_history_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/routed_server.dart';

class MockRemote extends Mock implements HistoryRemoteDataSource {}

class MockRepository extends Mock implements HistoryRepository {}

void main() {
  test('API : page demandée, statuts, autre partie et pagination', () async {
    final server = RoutedServer()
      ..on('GET client/deliveries', {
        'data': [
          {
            'id': '01ab',
            'status': 'delivered',
            'pickup': {'address': 'Plateau'},
            'dropoff': {'address': 'Angré'},
            'proposed_price': 1500,
            'final_price': 1800,
            'created_at': '2026-12-19T13:18:57+00:00',
            'driver': {'name': 'Yao K.'},
            'my_rating': 4,
          },
          {
            'id': '01ac',
            'status': 'something_new',
            'pickup': {'address': 'A'},
            'dropoff': {'address': 'B'},
            'proposed_price': 900,
            'created_at': '2026-12-19T10:00:00+00:00',
          },
        ],
        'meta': {'current_page': 2, 'last_page': 3},
      });
    final model = await ApiHistoryRemoteDataSource(server.dio()).page(2);
    expect(server.requests.single.queryParameters, {'page': 2});
    expect(model.page, 2);
    expect(model.lastPage, 3);
    final first = model.rides.first;
    expect(first.price, 1800);
    expect(first.counterpartName, 'Yao K.');
    expect(first.myRating, 4);
    expect(first.createdAt.isUtc, isFalse);
    // Un statut inconnu est ignoré par le repository, pas par la source.
    final remote = MockRemote();
    when(() => remote.page(2)).thenAnswer((_) async => model);
    final result = await HistoryRepositoryImpl(remote).page(2);
    final page = (result as Success<RideHistoryPage>).value;
    expect(page.rides.single.status, HistoryStatus.delivered);
    expect(page.hasMore, isTrue);
  });

  test('repository hors réseau : NetworkFailure', () async {
    final remote = MockRemote();
    when(() => remote.page(1)).thenThrow(const NetworkException());
    expect(
      await HistoryRepositoryImpl(remote).page(1),
      const ErrorResult<RideHistoryPage>(NetworkFailure()),
    );
  });

  test('le simulacre renvoie une seule page', () async {
    final page = await const MockHistoryRemoteDataSource().page(1);
    expect(page.rides, isNotEmpty);
    expect(page.lastPage, 1);
  });

  test('use case : transmet la page demandée', () async {
    final repository = MockRepository();
    const value = RideHistoryPage(rides: [], page: 3, hasMore: false);
    when(
      () => repository.page(3),
    ).thenAnswer((_) async => const Success(value));
    expect(
      await LoadHistoryUseCase(repository)(const LoadHistoryParams(3)),
      const Success(value),
    );
  });

  test('courses en cours : relues avec le droit de commander', () async {
    final server = RoutedServer()
      ..on('GET client/deliveries', {
        'data': [
          {
            'id': '01ad',
            'status': 'to_pickup',
            'pickup': {'address': 'Plateau'},
            'dropoff': {'address': 'Angré'},
            'proposed_price': 1500,
            'final_price': 1700,
            'created_at': '2026-12-19T14:55:00+00:00',
          },
        ],
        'can_order': false,
      });
    final active = await ApiHistoryRemoteDataSource(
      server.dio(),
    ).watchActive().first;
    expect(server.requests.single.queryParameters, {'state': 'ongoing'});
    expect(active.canOrder, isFalse);
    expect(active.rides.single.statusCode, 'to_pickup');
  });
}
