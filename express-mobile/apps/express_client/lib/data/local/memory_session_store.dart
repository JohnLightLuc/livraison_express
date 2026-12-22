import '../models/auth/account_model.dart';
import 'session_store.dart';

/// Session conservée en mémoire (tests).
class MemorySessionStore implements SessionStore {
  AccountModel? _account;

  @override
  Future<AccountModel?> read() async {
    return _account;
  }

  @override
  Future<void> write(AccountModel? account) async {
    _account = account;
  }
}
