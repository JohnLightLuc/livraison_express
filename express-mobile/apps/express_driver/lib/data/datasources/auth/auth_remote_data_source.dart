import '../../models/auth/account_model.dart';
import '../../models/auth/otp_challenge_model.dart';

/// Appels distants d'authentification du livreur.
abstract interface class AuthRemoteDataSource {
  /// Demande l'envoi d'un code SMS.
  Future<OtpChallengeModel> requestOtp(String phone);

  /// Vérifie le code ; renvoie le compte (créé à la volée s'il n'existe pas).
  Future<AccountModel> verifyOtp({required String phone, required String code});

  /// Envoie le dossier d'inscription ; le compte passe « en validation ».
  ///
  /// [documentPaths] : fichier local de la photo par code de document ;
  /// [expiryDates] : date d'expiration (`AAAA-MM-JJ`) par code de document.
  Future<AccountModel> submitApplication({
    required String accountId,
    required String firstName,
    required String lastName,
    required String zoneCode,
    required String vehicleCode,
    required Map<String, String> documentPaths,
    required Map<String, String> expiryDates,
  });

  /// Remplace un document refusé, puis renvoie le compte à jour.
  ///
  /// [expiryDate] (`AAAA-MM-JJ`) : pour les documents qui expirent.
  Future<AccountModel> replaceDocument({
    required String documentCode,
    required String photoPath,
    String? expiryDate,
  });

  /// Relit le compte sur le serveur (statut, dossier, motif de blocage).
  Future<AccountModel> fetchAccount();

  /// Révoque le jeton d'accès côté serveur (sans effet avec les simulacres).
  Future<void> revokeSession();
}
