import '../../models/auth/account_model.dart';
import '../../models/auth/otp_challenge_model.dart';

/// Appels distants d'authentification du livreur.
abstract interface class AuthRemoteDataSource {
  /// Demande l'envoi d'un code SMS.
  Future<OtpChallengeModel> requestOtp(String phone);

  /// Vérifie le code ; renvoie le compte (créé à la volée s'il n'existe pas).
  Future<AccountModel> verifyOtp({required String phone, required String code});

  /// Envoie le dossier d'inscription ; le compte passe « en validation ».
  Future<AccountModel> submitApplication({
    required String accountId,
    required String firstName,
    required String lastName,
    required String zoneCode,
    required String vehicleCode,
    required List<String> documentCodes,
  });

  /// Développement : valide le dossier de [accountId].
  Future<AccountModel> approve(String accountId);
}
