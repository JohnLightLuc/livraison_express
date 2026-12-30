/// Signal « une course a changé » : websocket Reverb, notification push au
/// premier plan, ou simple délai si rien n'arrive.
abstract interface class LiveUpdatesDataSource {
  /// Vrai quand le serveur temps réel est joignable : les relectures de
  /// sécurité peuvent alors s'espacer.
  bool get isLive;

  /// Noms des changements signalés par le serveur (`account.updated`,
  /// `credit.updated`, `delivery.updated`…), d'où qu'ils viennent.
  Stream<String> get signals;

  /// Attend le prochain signal, au plus [max] : le premier canal qui prévient gagne.
  Future<void> wait(Duration max);
}
