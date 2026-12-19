import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/entities/auth/account.dart';
import '../../../domain/usecases/auth/restore_session_use_case.dart';
import '../../../domain/usecases/auth/sign_out_use_case.dart';
import '../../../domain/usecases/auth/watch_session_use_case.dart';
import '../../../domain/usecases/push/disable_push_use_case.dart';
import '../../../domain/usecases/push/enable_push_use_case.dart';
import 'session_event.dart';
import 'session_state.dart';
import 'session_status.dart';

/// Source de vérité de la session ; pilote la redirection du routeur.
@singleton
class SessionBloc extends Bloc<SessionEvent, SessionState> {
  /// Crée le BLoC ; ne reçoit que des use cases.
  SessionBloc(
    this._restore,
    this._watch,
    this._signOut,
    this._enablePush,
    this._disablePush,
  ) : super(const SessionState()) {
    on<SessionStarted>(_onStarted, transformer: restartable());
    on<SessionSignOutRequested>(_onSignOut, transformer: droppable());
  }

  final RestoreSessionUseCase _restore;
  final WatchSessionUseCase _watch;
  final SignOutUseCase _signOut;
  final EnablePushUseCase _enablePush;
  final DisablePushUseCase _disablePush;

  /// Compte pour lequel ce téléphone reçoit déjà les notifications.
  String? _pushAccountId;

  Future<void> _onStarted(
    SessionStarted event,
    Emitter<SessionState> emit,
  ) async {
    await _restore(const NoParams());
    await emit.forEach<Account?>(
      _watch(),
      onData: (account) {
        _syncPush(account);
        return account == null
            ? const SessionState(status: SessionStatus.signedOut)
            : SessionState(status: SessionStatus.signedIn, account: account);
      },
    );
  }

  Future<void> _onSignOut(
    SessionSignOutRequested event,
    Emitter<SessionState> emit,
  ) async {
    // Avant la déconnexion : le serveur exige encore le jeton d'accès.
    await _disablePush(const NoParams());
    _pushAccountId = null;
    await _signOut(const NoParams());
  }

  /// Une fois par compte connecté ; l'enregistrement ne retarde pas l'affichage.
  void _syncPush(Account? account) {
    if (account == null) {
      _pushAccountId = null;
      return;
    }
    if (_pushAccountId == account.id) return;
    _pushAccountId = account.id;
    unawaited(_enablePush(const NoParams()));
  }
}
