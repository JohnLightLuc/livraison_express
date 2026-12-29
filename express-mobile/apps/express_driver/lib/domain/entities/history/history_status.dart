/// Statut d'une course dans l'historique (regroupe les statuts du serveur).
enum HistoryStatus {
  /// Recherche de livreur ou négociation.
  searching({'requested', 'negotiating'}),

  /// Livreur choisi, course en cours.
  ongoing({'accepted', 'to_pickup', 'picked_up', 'delivering'}),

  /// Colis livré.
  delivered({'delivered'}),

  /// Course annulée ou expirée.
  cancelled({'cancelled'}),

  /// Litige ouvert.
  disputed({'disputed'});

  const HistoryStatus(this.codes);

  /// Codes du contrat API regroupés sous ce statut.
  final Set<String> codes;

  /// Statut du code [code] ; `null` s'il est inconnu.
  static HistoryStatus? fromCode(String? code) {
    for (final s in values) {
      if (s.codes.contains(code)) return s;
    }
    return null;
  }
}
