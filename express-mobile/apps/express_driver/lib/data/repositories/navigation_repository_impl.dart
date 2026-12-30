import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/job/geo_point.dart';
import '../../domain/repositories/navigation_repository.dart';
import '../datasources/navigation/navigation_launcher.dart';

/// Implémentation de [NavigationRepository] : convertit les échecs en [Failure].
@LazySingleton(as: NavigationRepository)
class NavigationRepositoryImpl implements NavigationRepository {
  /// Crée le repository.
  const NavigationRepositoryImpl(this._launcher);

  final NavigationLauncher _launcher;

  @override
  Future<Result<void>> navigateTo(GeoPoint destination) async {
    try {
      final opened = await _launcher.navigate(
        latitude: destination.latitude,
        longitude: destination.longitude,
      );
      return opened
          ? const Success(null)
          : const ErrorResult(NotFoundFailure());
    } catch (_) {
      return const ErrorResult(UnknownFailure());
    }
  }
}
