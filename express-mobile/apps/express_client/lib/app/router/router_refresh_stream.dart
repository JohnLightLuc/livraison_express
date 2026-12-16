import 'dart:async';

import 'package:flutter/foundation.dart';

/// [Listenable] qui notifie go_router à chaque émission de [stream]
/// (utilisé avec `SessionBloc.stream` pour ré-évaluer le `redirect`).
class RouterRefreshStream implements Listenable {
  /// Crée un [RouterRefreshStream].
  RouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.listen((_) {
      for (final listener in List<VoidCallback>.of(_listeners)) {
        listener();
      }
    });
  }

  final List<VoidCallback> _listeners = <VoidCallback>[];
  late final StreamSubscription<dynamic> _subscription;

  @override
  void addListener(VoidCallback listener) => _listeners.add(listener);

  @override
  void removeListener(VoidCallback listener) => _listeners.remove(listener);

  /// Arrête l'écoute du flux.
  void dispose() => unawaited(_subscription.cancel());
}
