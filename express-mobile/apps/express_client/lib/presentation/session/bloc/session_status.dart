/// Phase de la session.
enum SessionStatus {
  /// Restauration en cours : le splash reste affiché.
  unknown,

  /// Aucun compte connecté.
  signedOut,

  /// Un compte est connecté (profil à compléter, bloqué ou actif).
  signedIn,
}
