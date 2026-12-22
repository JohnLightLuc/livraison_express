/// Étape d'une course rouverte depuis l'historique ou l'accueil.
enum OpenRideStage {
  /// Recherche de livreur : les offres arrivent.
  searching({'requested', 'negotiating'}),

  /// Livreur choisi : suivi de la course.
  tracking({'accepted', 'to_pickup', 'picked_up', 'delivering'}),

  /// Colis livré.
  delivered({'delivered', 'disputed'}),

  /// Course annulée ou expirée.
  closed({'cancelled'});

  const OpenRideStage(this.codes);

  /// Codes du contrat API regroupés sous cette étape.
  final Set<String> codes;

  /// Étape du code [code] ; `null` s'il est inconnu.
  static OpenRideStage? fromCode(String? code) {
    for (final s in values) {
      if (s.codes.contains(code)) return s;
    }
    return null;
  }
}
