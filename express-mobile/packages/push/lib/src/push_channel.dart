/// Canal Android d'une notification. Ses identifiants sont ceux du serveur.
///
/// Le son et l'importance d'un canal ne changent plus une fois créé : un autre
/// réglage demande un autre identifiant.
final class PushChannel {
  /// Crée un canal.
  const PushChannel({
    required this.id,
    required this.name,
    required this.description,
    this.ringtone = false,
  });

  /// Nouvelles demandes de course : sonnerie longue, priorité maximale.
  static const requests = PushChannel(
    id: 'express_requests',
    name: 'Nouvelles courses',
    description: 'Sonnerie à chaque nouvelle demande de course.',
    ringtone: true,
  );

  /// Suivi des courses : offres, livreur en route, livraison.
  static const updates = PushChannel(
    id: 'express_updates',
    name: 'Suivi des courses',
    description: 'Offres, avancement et fin de vos courses.',
  );

  /// Nom du fichier de la sonnerie, sans extension (`res/raw` sur Android, `.caf` sur iOS).
  static const String ringtoneSound = 'course';

  /// Identifiant envoyé par le serveur.
  final String id;

  /// Nom affiché dans les réglages du téléphone.
  final String name;

  /// Description affichée dans les réglages du téléphone.
  final String description;

  /// Vrai si le canal joue la sonnerie des demandes.
  final bool ringtone;
}
