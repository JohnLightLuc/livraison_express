/// Documents exigés pour activer un compte livreur.
enum DocumentKind {
  /// Pièce d'identité.
  identity('identity'),

  /// Permis de conduire.
  license('license'),

  /// Carte grise du véhicule.
  registration('registration'),

  /// Attestation d'assurance.
  insurance('insurance'),

  /// Photo de profil.
  photo('photo');

  const DocumentKind(this.code);

  /// Code du contrat API.
  final String code;
}
