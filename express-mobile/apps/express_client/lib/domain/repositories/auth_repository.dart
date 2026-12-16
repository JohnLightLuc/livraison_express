import 'package:core/core.dart';

import '../entities/auth/account.dart';
import '../entities/auth/otp_challenge.dart';

/// Authentification et session du client.
abstract interface class AuthRepository {
  /// Envoie un code SMS à [phone] (10 chiffres).
  Future<Result<OtpChallenge>> requestOtp(String phone);

  /// Vérifie [code] ; ouvre la session en cas de succès.
  Future<Result<Account>> verifyOtp({
    required String phone,
    required String code,
  });

  /// Complète le profil du compte connecté.
  Future<Result<Account>> completeProfile({
    required String firstName,
    required String lastName,
  });

  /// Restaure la session précédente, `null` s'il n'y en a pas.
  Future<Result<Account?>> restoreSession();

  /// Ferme la session.
  Future<Result<void>> signOut();

  /// Compte courant, ré-émis à chaque changement ; `null` = déconnecté.
  Stream<Account?> watchSession();
}
