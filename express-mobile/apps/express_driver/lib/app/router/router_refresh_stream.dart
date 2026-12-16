import 'dart:async';

import 'package:flutter/foundation.dart';

/// [Listenable] qui notifie go_router à chaque émission d'un des flux [streams]
/// (session, introduction…) pour ré-évaluer le `redirect`.
class RouterRefreshStream implements Listenable {
  /// Crée un [RouterRefreshStream].
  RouterRefreshStream(Iterable<Stream<dynamic>> streams) {
    for (final stream in streams) {
      _subscriptions.add(
        stream.listen((_) {
          for (final listener in List<VoidCallback>.of(_listeners)) {
            listener();
          }
        }),
      );
    }
  }

  final List<VoidCallback> _listeners = <VoidCallback>[];
  final List<StreamSubscription<dynamic>> _subscriptions = [];

  @override
  void addListener(VoidCallback listener) => _listeners.add(listener);

  @override
  void removeListener(VoidCallback listener) => _listeners.remove(listener);

  /// Arrête l'écoute des flux.
  void dispose() {
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
  }
}
