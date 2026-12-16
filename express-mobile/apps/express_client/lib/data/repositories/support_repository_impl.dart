import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/support/support_channel.dart';
import '../../domain/repositories/support_repository.dart';
import '../datasources/support/support_launcher.dart';

/// Implémentation de [SupportRepository] : convertit les échecs en [Failure].
@LazySingleton(as: SupportRepository)
class SupportRepositoryImpl implements SupportRepository {
  /// Crée le repository.
  const SupportRepositoryImpl(this._launcher);

  final SupportLauncher _launcher;

  @override
  Future<Result<void>> open(SupportChannel channel) async {
    try {
      final opened = await _launcher.launch(channel);
      return opened
          ? const Success(null)
          : const ErrorResult(NotFoundFailure());
    } catch (_) {
      return const ErrorResult(UnknownFailure());
    }
  }
}
