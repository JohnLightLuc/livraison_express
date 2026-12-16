import '../failure/failure.dart';

part 'success.dart';
part 'error_result.dart';

/// Issue d'une opération : [Success] ou [ErrorResult], sans exception.
sealed class Result<T> {
  const Result();
}
