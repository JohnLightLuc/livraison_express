import '../../models/auth/account_model.dart';
import '../../models/auth/otp_challenge_model.dart';

/// Appels distants d'authentification du client.
abstract interface class AuthRemoteDataSource {
  /// Demande l'envoi d'un code SMS.
  Future<OtpChallengeModel> requestOtp(String phone);

  /// Vérifie le code ; renvoie le compte (créé à la volée s'il n'existe pas).
  Future<AccountModel> verifyOtp({required String phone, required String code});

  /// Enregistre le prénom et le nom.
  Future<AccountModel> completeProfile({
    required String accountId,
    required String firstName,
    required String lastName,
  });

  /// Relit le compte sur le serveur (statut, motif de blocage).
  Future<AccountModel> fetchAccount();

  /// Révoque le jeton d'accès côté serveur (sans effet avec les simulacres).
  Future<void> revokeSession();
}
