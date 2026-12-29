/// Événement diffusé par le serveur sur un canal.
final class RealtimeEvent {
  /// Crée un événement.
  const RealtimeEvent({
    required this.name,
    required this.channel,
    required this.data,
  });

  /// Nom de l'événement (ex. `delivery.requested`).
  final String name;

  /// Canal d'origine (ex. `private-user.2`).
  final String channel;

  /// Données de l'événement.
  final Map<String, dynamic> data;
}
