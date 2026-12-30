import 'package:core/core.dart';

/// Répertoire du téléphone.
abstract interface class ContactRepository {
  /// Numéro choisi par l'utilisateur ; `null` s'il renonce.
  Future<Result<String?>> pickPhone();
}
