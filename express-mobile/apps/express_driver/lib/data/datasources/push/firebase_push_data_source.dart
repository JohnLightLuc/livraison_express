import 'package:push/push.dart';

import 'push_data_source.dart';

/// Firebase Cloud Messaging.
///
/// Le service n'est créé qu'au premier appel : si Firebase n'a pas démarré,
/// l'erreur reste dans l'appel au lieu d'empêcher l'application de s'ouvrir.
class FirebasePushDataSource implements PushDataSource {
  /// Crée la source.
  FirebasePushDataSource();

  PushService? _instance;

  PushService get _service => _instance ??= PushService();

  @override
  String get platform => _service.platform;

  @override
  Stream<String> get tokenRefreshes => _service.tokenRefreshes;

  @override
  Future<String?> start() => _service.start();

  @override
  Future<void> stop() => _service.stop();

  @override
  Stream<Map<String, String>> get received => _service.received;

  @override
  Stream<Map<String, String>> get opened => _service.opened;
}
