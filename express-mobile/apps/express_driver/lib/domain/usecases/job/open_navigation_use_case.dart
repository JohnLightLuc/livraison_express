import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../entities/job/geo_point.dart';
import '../../repositories/navigation_repository.dart';

/// Ouvre Google Maps en navigation jusqu'au prochain arrêt de la course.
@injectable
class OpenNavigationUseCase implements UseCase<void, GeoPoint> {
  /// Crée le cas d'usage.
  const OpenNavigationUseCase(this._repository);

  final NavigationRepository _repository;

  @override
  Future<Result<void>> call(GeoPoint params) => _repository.navigateTo(params);
}
