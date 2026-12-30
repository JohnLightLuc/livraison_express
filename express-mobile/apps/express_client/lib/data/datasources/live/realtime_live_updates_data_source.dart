import 'dart:async';

import 'package:dio/dio.dart';
import 'package:realtime/realtime.dart';

import '../../local/session_store.dart';
import '../push/push_data_source.dart';
import 'live_updates_data_source.dart';

/// Réveil immédiat par Reverb (canal privé `user.{id}`) ou par une
/// notification push reçue au premier plan, le premier arrivé gagnant.
///
/// La connexion suit le compte enregistré : elle s'ouvre au premier [wait] et
/// change de canal si un autre compte se connecte.
class RealtimeLiveUpdatesDataSource implements LiveUpdatesDataSource {
  /// Crée la source ; [api] signe les abonnements (`broadcasting/auth`).
  RealtimeLiveUpdatesDataSource({
    required Uri endpoint,
    required Dio api,
    required this._store,
    required PushDataSource push,
    RealtimeClient? client,
  }) : _client =
           client ??
           RealtimeClient(
             uri: endpoint,
             authorize: (socketId, channel) async {
               final response = await api.post<Map<String, dynamic>>(
                 'broadcasting/auth',
                 data: {'socket_id': socketId, 'channel_name': channel},
               );
               return '${response.data!['auth']}';
             },
           ) {
    _client.events.listen((e) => _signal(e.name));
    // Notification reçue au premier plan, ou touchée depuis l'arrière-plan.
    for (final source in [push.received, push.opened]) {
      source.listen((data) => _signal('${data['type']}'));
    }
  }

  /// Course, livreur, compte ou crédit : tout changement réveille les relectures.
  static const List<String> _prefixes = [
    'delivery.',
    'driver.',
    'account.',
    'credit.',
  ];

  final StreamController<String> _signals = StreamController.broadcast();

  final SessionStore _store;
  final RealtimeClient _client;
  final List<Completer<void>> _waiters = [];
  String? _channel;

  @override
  bool get isLive => _client.isConnected;

  @override
  Stream<String> get signals => _signals.stream;

  @override
  Future<void> wait(Duration max) async {
    await _follow();
    final waiter = Completer<void>();
    _waiters.add(waiter);
    final timer = Timer(max, () {
      _waiters.remove(waiter);
      if (!waiter.isCompleted) waiter.complete();
    });
    await waiter.future;
    timer.cancel();
  }

  /// Suit le canal du compte enregistré (aucun sans session).
  Future<void> _follow() async {
    final account = await _store.read();
    final channel = account?.token == null
        ? null
        : 'private-user.${account!.id}';
    if (channel == _channel) return;
    final previous = _channel;
    if (previous != null) _client.unsubscribe(previous);
    _channel = channel;
    if (channel != null) _client.subscribe(channel);
  }

  void _signal(String name) {
    if (!_prefixes.any(name.startsWith)) return;
    _signals.add(name);
    final waiters = List.of(_waiters);
    _waiters.clear();
    for (final waiter in waiters) {
      if (!waiter.isCompleted) waiter.complete();
    }
  }
}
