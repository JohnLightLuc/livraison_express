import 'dart:async';

import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../domain/repositories/push_repository.dart';
import '../datasources/auth/network_exception.dart';
import '../datasources/push/device_remote_data_source.dart';
import '../datasources/push/push_data_source.dart';

/// Implémentation de [PushRepository] : convertit les exceptions en [Failure].
@LazySingleton(as: PushRepository)
class PushRepositoryImpl implements PushRepository {
  /// Crée le repository.
  PushRepositoryImpl(this._push, this._devices);

  final PushDataSource _push;
  final DeviceRemoteDataSource _devices;
  StreamSubscription<String>? _refreshes;
  String? _token;

  @override
  Future<Result<void>> enable() async {
    try {
      final token = await _push.start();
      if (token == null) return const Success(null);
      _token = token;
      await _devices.register(token: token, platform: _push.platform);
      _refreshes ??= _push.tokenRefreshes.listen(_onRefresh);
      return const Success(null);
    } on NetworkException {
      return const ErrorResult(NetworkFailure());
    } catch (_) {
      return const ErrorResult(UnknownFailure());
    }
  }

  @override
  Future<Result<void>> disable() async {
    final token = _token;
    _token = null;
    await _refreshes?.cancel();
    _refreshes = null;
    try {
      if (token != null) await _devices.unregister(token);
      await _push.stop();
    } catch (_) {
      // La déconnexion retire de toute façon le téléphone côté serveur.
    }
    return const Success(null);
  }

  void _onRefresh(String token) {
    _token = token;
    unawaited(
      _devices
          .register(token: token, platform: _push.platform)
          .then((_) {}, onError: (Object _) {}),
    );
  }
}
