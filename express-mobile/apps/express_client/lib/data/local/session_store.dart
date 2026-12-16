import '../models/auth/account_model.dart';

/// Stockage local de la session (compte courant).
abstract interface class SessionStore {
  /// Compte enregistré, ou `null`.
  Future<AccountModel?> read();

  /// Enregistre [account] ; `null` efface la session.
  Future<void> write(AccountModel? account);
}
