import 'package:injectable/injectable.dart';

import '../models/auth/account_model.dart';
import 'session_store.dart';

/// Session conservée en mémoire (remplaçable par un stockage sécurisé).
@LazySingleton(as: SessionStore)
class MemorySessionStore implements SessionStore {
  AccountModel? _account;

  @override
  Future<AccountModel?> read() async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    return _account;
  }

  @override
  Future<void> write(AccountModel? account) async {
    _account = account;
  }
}
