import 'package:core/core.dart';

import '../entities/auth/account.dart';
import '../entities/auth/document_replacement.dart';
import '../entities/auth/driver_application.dart';
import '../entities/auth/otp_challenge.dart';

/// Authentification, inscription et session du livreur.
abstract interface class AuthRepository {
  /// Envoie un code SMS à [phone] (10 chiffres).
  Future<Result<OtpChallenge>> requestOtp(String phone);

  /// Vérifie [code] ; ouvre la session en cas de succès.
  Future<Result<Account>> verifyOtp({
    required String phone,
    required String code,
  });

  /// Envoie le dossier d'inscription ; le compte passe « en validation ».
  Future<Result<Account>> submitApplication(DriverApplication application);

  /// Renvoie un document refusé ; il repasse en vérification.
  Future<Result<Account>> replaceDocument(DocumentReplacement replacement);

  /// Relit le compte sur le serveur (dossier validé, refusé, compte bloqué).
  Future<Result<Account>> refreshAccount();

  /// Restaure la session précédente, `null` s'il n'y en a pas.
  Future<Result<Account?>> restoreSession();

  /// Ferme la session.
  Future<Result<void>> signOut();

  /// Compte courant, ré-émis à chaque changement ; `null` = déconnecté.
  Stream<Account?> watchSession();
}
