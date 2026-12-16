part of 'result.dart';

/// Résultat réussi, porteur d'une valeur.
final class Success<T> extends Result<T> {
  /// Crée un résultat réussi contenant [value].
  const Success(this.value);

  /// Valeur produite par l'opération.
  final T value;

  @override
  bool operator ==(Object other) => other is Success<T> && other.value == value;

  @override
  int get hashCode => Object.hash(Success, value);
}
