import '../result/result.dart';

/// Cas d'usage unique : reçoit des [P] et renvoie un [Result] de [T].
abstract interface class UseCase<T, P> {
  /// Exécute le cas d'usage avec [params].
  Future<Result<T>> call(P params);
}
