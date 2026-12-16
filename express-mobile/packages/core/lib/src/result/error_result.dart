part of 'result.dart';

/// Résultat en échec, porteur d'un [Failure].
final class ErrorResult<T> extends Result<T> {
  /// Crée un résultat en échec à partir de [failure].
  const ErrorResult(this.failure);

  /// Cause métier de l'échec.
  final Failure failure;

  @override
  bool operator ==(Object other) =>
      other is ErrorResult<T> && other.failure == failure;

  @override
  int get hashCode => Object.hash(ErrorResult, failure);
}
