import 'package:core/core.dart';

import '../entities/job/geo_point.dart';

/// Itinéraire guidé dans une application de navigation du téléphone.
abstract interface class NavigationRepository {
  /// Ouvre la navigation jusqu'à [destination].
  Future<Result<void>> navigateTo(GeoPoint destination);
}
