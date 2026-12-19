/// Signe l'abonnement à un canal privé : renvoie la valeur `auth` donnée par
/// le serveur (`POST /broadcasting/auth`) pour [socketId] et [channel].
typedef ChannelAuthorizer =
    Future<String> Function(String socketId, String channel);
