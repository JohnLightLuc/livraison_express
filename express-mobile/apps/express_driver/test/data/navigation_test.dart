import 'package:core/core.dart';
import 'package:express_driver/data/datasources/navigation/google_maps_navigation_launcher.dart';
import 'package:express_driver/data/datasources/navigation/navigation_launcher.dart';
import 'package:express_driver/data/repositories/navigation_repository_impl.dart';
import 'package:express_driver/domain/entities/job/geo_point.dart';
import 'package:express_driver/domain/repositories/navigation_repository.dart';
import 'package:express_driver/domain/usecases/job/open_navigation_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockLauncher extends Mock implements NavigationLauncher {}

class MockRepository extends Mock implements NavigationRepository {}

void main() {
  test('lien Google Maps en guidage vers la destination', () {
    final uri = GoogleMapsNavigationLauncher.directions(
      latitude: 5.4067,
      longitude: -3.9936,
    );
    expect(uri.host, 'www.google.com');
    expect(uri.queryParameters['destination'], '5.4067,-3.9936');
    expect(uri.queryParameters['dir_action'], 'navigate');
  });

  test('aucune application capable : NotFoundFailure', () async {
    final launcher = MockLauncher();
    when(
      () => launcher.navigate(
        latitude: any(named: 'latitude'),
        longitude: any(named: 'longitude'),
      ),
    ).thenAnswer((_) async => false);
    expect(
      await NavigationRepositoryImpl(
        launcher,
      ).navigateTo(const GeoPoint(5, -4)),
      const ErrorResult<void>(NotFoundFailure()),
    );
  });

  test('use case : transmet la destination', () async {
    final repository = MockRepository();
    when(
      () => repository.navigateTo(const GeoPoint(5, -4)),
    ).thenAnswer((_) async => const Success(null));
    expect(
      await OpenNavigationUseCase(repository)(const GeoPoint(5, -4)),
      const Success<void>(null),
    );
  });
}
