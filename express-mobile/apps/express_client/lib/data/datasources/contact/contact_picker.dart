/// Répertoire du téléphone.
abstract interface class ContactPicker {
  /// Fait choisir un numéro ; `null` si l'utilisateur renonce.
  Future<String?> pickPhone();
}
