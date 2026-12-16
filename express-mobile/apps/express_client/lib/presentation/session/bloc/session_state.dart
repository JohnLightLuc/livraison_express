import 'package:equatable/equatable.dart';

import '../../../domain/entities/auth/account.dart';
import 'session_status.dart';

/// État de la session.
final class SessionState extends Equatable {
  /// Crée un état de session.
  const SessionState({this.status = SessionStatus.unknown, this.account});

  /// Phase courante.
  final SessionStatus status;

  /// Compte connecté, le cas échéant.
  final Account? account;

  @override
  List<Object?> get props => [status, account];
}
