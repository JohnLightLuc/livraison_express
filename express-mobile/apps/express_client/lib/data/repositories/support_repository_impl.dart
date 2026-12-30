import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/support/support_channel.dart';
import '../../domain/entities/support/support_contacts.dart';
import '../../domain/repositories/support_repository.dart';
import '../datasources/auth/network_exception.dart';
import '../datasources/support/support_launcher.dart';
import '../datasources/support/support_remote_data_source.dart';
import '../mappers/support_contacts_mapper.dart';

/// Implémentation de [SupportRepository] : garde la dernière lecture réussie
/// en mémoire et convertit les échecs en [Failure].
@LazySingleton(as: SupportRepository)
class SupportRepositoryImpl implements SupportRepository {
  /// Crée le repository.
  SupportRepositoryImpl(this._launcher, this._remote);

  final SupportLauncher _launcher;
  final SupportRemoteDataSource _remote;
  SupportContacts? _cached;

  @override
  Future<Result<SupportContacts>> readContacts() =>
      _guard(() async => Success(await _fetch()));

  @override
  Future<Result<void>> open(SupportChannel channel) => _guard(() async {
    final contacts = _cached ?? await _fetch();
    final contact = switch (channel) {
      SupportChannel.phone => contacts.phone,
      SupportChannel.whatsapp => contacts.whatsapp,
      SupportChannel.email => contacts.email,
    };
    return contact != null && await _launcher.launch(channel, contact)
        ? const Success(null)
        : const ErrorResult(NotFoundFailure());
  });

  Future<SupportContacts> _fetch() async =>
      _cached = SupportContactsMapper.toEntity(await _remote.read());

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
