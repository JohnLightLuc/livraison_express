import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/support/support_channel.dart';
import '../../domain/entities/support/support_contacts.dart';
import '../../domain/repositories/support_repository.dart';
import '../datasources/auth/network_exception.dart';
import '../datasources/config/config_remote_data_source.dart';
import '../datasources/support/support_launcher.dart';

/// Implémentation de [SupportRepository] : convertit les échecs en [Failure].
@LazySingleton(as: SupportRepository)
class SupportRepositoryImpl implements SupportRepository {
  /// Crée le repository.
  const SupportRepositoryImpl(this._launcher, this._config);

  final SupportLauncher _launcher;
  final ConfigRemoteDataSource _config;

  @override
  Future<Result<SupportContacts>> readContacts() => _guard(() async {
    final config = await _config.read();
    return Success(
      SupportContacts(
        phone: config.phone,
        email: config.email,
        hours: config.hours,
      ),
    );
  });

  @override
  Future<Result<void>> open(SupportChannel channel) => _guard(() async {
    final config = await _config.read();
    final contact = switch (channel) {
      SupportChannel.phone => config.phone,
      SupportChannel.whatsapp => config.whatsapp,
      SupportChannel.email => config.email,
    };
    return contact != null && await _launcher.launch(channel, contact)
        ? const Success(null)
        : const ErrorResult(NotFoundFailure());
  });

  Future<Result<T>> _guard<T>(Future<Result<T>> Function() action) async {
    try {
      return await action();
    } on NetworkException {
      return const ErrorResult(NetworkFailure());
    } catch (_) {
      return const ErrorResult(UnknownFailure());
    }
  }
}
