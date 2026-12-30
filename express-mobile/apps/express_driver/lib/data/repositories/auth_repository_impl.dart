import 'dart:async';

import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/auth/account.dart';
import '../../domain/entities/auth/document_replacement.dart';
import '../../domain/entities/auth/driver_application.dart';
import '../../domain/entities/auth/otp_challenge.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth/auth_remote_data_source.dart';
import '../datasources/auth/invalid_code_exception.dart';
import '../datasources/auth/network_exception.dart';
import '../datasources/auth/rate_limited_exception.dart';
import '../datasources/auth/session_expired_exception.dart';
import '../datasources/live/live_updates_data_source.dart';
import '../local/session_guard.dart';
import '../local/session_store.dart';
import '../mappers/account_mapper.dart';
import '../mappers/otp_challenge_mapper.dart';
import '../models/auth/account_model.dart';

/// Implémentation de [AuthRepository] : convertit les exceptions en [Failure].
@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  /// Crée le repository.
  AuthRepositoryImpl(
    this._remote,
    this._store,
    SessionGuard guard,
    LiveUpdatesDataSource live,
  ) {
    // Compte validé, document refusé, compte bloqué : la session se met à jour
    // et l'application change d'écran sans être relancée.
    live.signals
        .where((name) => name.startsWith(_accountSignal))
        .listen((_) => unawaited(_reloadAccount()));
    // Jeton refusé par le serveur : la session se ferme et l'utilisateur
    // revient à la connexion.
    guard.expired.listen((_) {
      if (_current != null) _publish(null);
    });
  }

  final AuthRemoteDataSource _remote;
  final SessionStore _store;
  final StreamController<Account?> _controller =
      StreamController<Account?>.broadcast();
  Account? _current;

  @override
  Future<Result<OtpChallenge>> requestOtp(String phone) => _guard(() async {
    final model = await _remote.requestOtp(phone);
    return OtpChallengeMapper.toEntity(model);
  });

  @override
  Future<Result<Account>> verifyOtp({
    required String phone,
    required String code,
  }) => _guard(() async {
    final model = await _remote.verifyOtp(phone: phone, code: code);
    return _open(model);
  });

  @override
  Future<Result<Account>> submitApplication(DriverApplication application) =>
      _guard(() async {
        final current = _current;
        if (current == null) throw const NetworkException();
        final model = await _remote.submitApplication(
          accountId: current.id,
          firstName: application.firstName,
          lastName: application.lastName,
          zoneCode: application.zone.code,
          vehicleCode: application.vehicle.code,
          documentPaths: {
            for (final e in application.documents.entries) e.key.code: e.value,
          },
          expiryDates: {
            for (final e in application.expiries.entries)
              e.key.code: _isoDate(e.value),
          },
        );
        return _open(model);
      });

  @override
  Future<Result<Account>> replaceDocument(DocumentReplacement replacement) =>
      _guard(() async {
        if (_current == null) throw const NetworkException();
        final expiry = replacement.expiry;
        return _open(
          await _remote.replaceDocument(
            documentCode: replacement.kind.code,
            photoPath: replacement.photoPath,
            expiryDate: expiry == null ? null : _isoDate(expiry),
          ),
        );
      });

  @override
  Future<Result<Account>> refreshAccount() => _guard(() async {
    if (_current == null) throw const NetworkException();
    return _open(await _remote.fetchAccount());
  });

  @override
  Future<Result<Account?>> restoreSession() => _guard(() async {
    var model = await _store.read();
    final token = model?.token;
    if (token != null) {
      try {
        model = (await _remote.fetchAccount()).withToken(token);
        await _store.write(model);
      } on SessionExpiredException {
        model = null;
        await _store.write(null);
      } on Object {
        // Hors ligne ou jeton refusé : on garde la session enregistrée.
      }
    }
    // Une session sans jeton (enregistrée par une ancienne version) est inutilisable.
    if (model != null && model.token == null) {
      model = null;
      await _store.write(null);
    }
    _current = model == null ? null : AccountMapper.toEntity(model);
    return _current;
  });

  @override
  Future<Result<void>> signOut() => _guard(() async {
    await _remote.revokeSession();
    await _store.write(null);
    _publish(null);
  });

  @override
  Stream<Account?> watchSession() async* {
    yield _current;
    yield* _controller.stream;
  }

  String _isoDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  /// Enregistre [model] ; une réponse sans jeton (profil, dossier) garde celui
  /// de la session, sans quoi les appels suivants partiraient sans jeton.
  Future<Account> _open(AccountModel model) async {
    final token = model.token ?? (await _store.read())?.token;
    await _store.write(token == null ? model : model.withToken(token));
    final account = AccountMapper.toEntity(model);
    _publish(account);
    return account;
  }

  static const String _accountSignal = 'account.';

  /// Relit le compte sans rien signaler en cas d'échec : la relecture
  /// suivante (ouverture de l'appli, tirer pour rafraîchir) rattrapera.
  Future<void> _reloadAccount() async {
    if (_current == null) return;
    try {
      await _open(await _remote.fetchAccount());
    } on Object {
      // Hors ligne ou session refusée (gérée par l'intercepteur).
    }
  }

  void _publish(Account? account) {
    _current = account;
    _controller.add(account);
  }

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } on InvalidCodeException {
      return const ErrorResult(InvalidCodeFailure());
    } on RateLimitedException {
      return const ErrorResult(RateLimitedFailure());
    } on NetworkException {
      return const ErrorResult(NetworkFailure());
    } catch (_) {
      return const ErrorResult(UnknownFailure());
    }
  }
}
