import 'dart:async';
import 'dart:convert';

import 'package:realtime/realtime.dart';
import 'package:stream_channel/stream_channel.dart';
import 'package:test/test.dart';

/// Serveur factice : chaque connexion ouvre un contrôleur dont on lit les envois.
class FakeServer {
  final List<StreamChannelController<dynamic>> sockets = [];
  final List<Map<String, dynamic>> sent = [];

  StreamChannel<dynamic> connect(Uri uri) {
    final socket = StreamChannelController<dynamic>();
    socket.foreign.stream.listen(
      (m) => sent.add(jsonDecode('$m') as Map<String, dynamic>),
    );
    sockets.add(socket);
    return socket.local;
  }

  void push(String event, Object data, {String? channel}) =>
      sockets.last.foreign.sink.add(
        jsonEncode({
          'event': event,
          'data': data is String ? data : jsonEncode(data),
          'channel': ?channel,
        }),
      );

  void establish([String socketId = '1.2']) => push(
    'pusher:connection_established',
    {'socket_id': socketId, 'activity_timeout': 30},
  );
}

Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 5));

void main() {
  late FakeServer server;
  late List<(String, String)> signed;

  RealtimeClient client({Duration retry = const Duration(milliseconds: 5)}) =>
      RealtimeClient(
        uri: RealtimeClient.endpoint(host: 'h', port: 8085, key: 'k'),
        connect: server.connect,
        retryMin: retry,
        authorize: (socketId, channel) async {
          signed.add((socketId, channel));
          return 'k:signature';
        },
      );

  setUp(() {
    server = FakeServer();
    signed = [];
  });

  test('adresse Reverb au format du protocole Pusher 7', () {
    final uri = RealtimeClient.endpoint(host: '10.0.2.2', port: 8085, key: 'k');
    expect(uri.toString(), startsWith('ws://10.0.2.2:8085/app/k?protocol=7'));
  });

  test('s’abonne au canal privé signé et relaie ses événements', () async {
    final realtime = client()..subscribe('private-user.2');
    final events = <RealtimeEvent>[];
    realtime.events.listen(events.add);
    server.establish();
    await settle();
    expect(signed, [('1.2', 'private-user.2')]);
    expect(server.sent.last, {
      'event': 'pusher:subscribe',
      'data': {'channel': 'private-user.2', 'auth': 'k:signature'},
    });
    server
      ..push(
        'pusher_internal:subscription_succeeded',
        '{}',
        channel: 'private-user.2',
      )
      ..push('delivery.requested', {'id': '42'}, channel: 'private-user.2')
      ..push('delivery.updated', {'id': '9'}, channel: 'private-user.9');
    await settle();
    expect(events, hasLength(1));
    expect(events.single.name, 'delivery.requested');
    expect(events.single.data, {'id': '42'});
    await realtime.close();
  });

  test('répond au ping du serveur', () async {
    final realtime = client()..subscribe('private-user.2');
    server.establish();
    await settle();
    server.push('pusher:ping', '{}');
    await settle();
    expect(server.sent.last['event'], 'pusher:pong');
    await realtime.close();
  });

  test('connexion perdue : se reconnecte et se réabonne', () async {
    final realtime = client()..subscribe('private-user.2');
    server.establish();
    await settle();
    await server.sockets.last.foreign.sink.close();
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(server.sockets, hasLength(2));
    server.establish('3.4');
    await settle();
    expect(signed.last, ('3.4', 'private-user.2'));
    await realtime.close();
  });

  test('plus aucun canal suivi : la connexion se ferme', () async {
    final realtime = client()..subscribe('private-user.2');
    server.establish();
    await settle();
    realtime.unsubscribe('private-user.2');
    expect(realtime.isConnected, isFalse);
    await settle();
    expect(server.sent.last['event'], 'pusher:unsubscribe');
    await realtime.close();
  });
}
