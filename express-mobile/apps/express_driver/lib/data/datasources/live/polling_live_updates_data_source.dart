import 'live_updates_data_source.dart';

/// Sans serveur temps réel : on attend simplement le délai complet.
class PollingLiveUpdatesDataSource implements LiveUpdatesDataSource {
  /// Crée la source.
  const PollingLiveUpdatesDataSource();

  @override
  bool get isLive => false;

  @override
  Stream<String> get signals => const Stream.empty();

  @override
  Future<void> wait(Duration max) => Future<void>.delayed(max);
}
