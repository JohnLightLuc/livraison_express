import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:express_client/data/datasources/live/realtime_live_updates_data_source.dart';
import 'package:express_client/data/datasources/push/push_data_source.dart';
import 'package:express_client/data/local/memory_session_store.dart';
import 'package:express_client/data/models/auth/account_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:realtime/realtime.dart';
import 'package:stream_channel/stream_channel.dart';

class FakePush implements PushDataSource {
  final StreamController<Map<String, String>> messages =
      StreamController.broadcast();

  @override
  Stream<Map<String, String>> get received => messages.stream;

  @override
  Stream<Map<String, String>> get opened => const Stream.empty();

  @override
  String get platform => 'android';

  @override
  Stream<String> get tokenRefreshes => const Stream.empty();

  @override
  Future<String?> start() async => null;

  @override
  Future<void> stop() async {}
}

void main() {
  late FakePush push;
  late MemorySessionStore store;
  late List<StreamChannelController<dynamic>> sockets;

  RealtimeLiveUpdatesDataSource source() => RealtimeLiveUpdatesDataSource(
    endpoint: Uri.parse('ws://test/app/k'),
    api: Dio(),
    store: store,
    push: push,
    client: RealtimeClient(
      uri: Uri.parse('ws://test/app/k'),
      authorize: (_, _) async => 'k:sig',
      connect: (_) {
        final socket = StreamChannelController<dynamic>();
        sockets.add(socket);
        return socket.local;
      },
    ),
  );

  setUp(() {
    push = FakePush();
    store = MemorySessionStore();
    sockets = [];
  });

  test('sans signal, attend le délai complet', () async {
    final watch = Stopwatch()..start();
    await source().wait(const Duration(milliseconds: 40));
    expect(watch.elapsedMilliseconds, greaterThanOrEqualTo(35));
  });

  test('une push « delivery.* » au premier plan réveille aussitôt', () async {
    final live = source();
    final watch = Stopwatch()..start();
    final waiting = live.wait(const Duration(seconds: 5));
    await Future<void>.delayed(const Duration(milliseconds: 5));
    push.messages.add({'type': 'delivery.requested', 'delivery_id': '42'});
    await waiting;
    expect(watch.elapsedMilliseconds, lessThan(1000));
  });

  test('un événement Reverb du canal du compte réveille aussitôt', () async {
    await store.write(
      const AccountModel(
        id: '2',
        phone: '0700000002',
        statusCode: 'active',
        token: 't',
      ),
    );
    final live = source();
    final watch = Stopwatch()..start();
    final waiting = live.wait(const Duration(seconds: 5));
    await Future<void>.delayed(const Duration(milliseconds: 5));
    expect(sockets, hasLength(1));
    sockets.single.foreign.sink
      ..add(
        jsonEncode({
          'event': 'pusher:connection_established',
          'data': jsonEncode({'socket_id': '1.1', 'activity_timeout': 30}),
        }),
      )
      ..add(
        jsonEncode({
          'event': 'delivery.updated',
          'channel': 'private-user.2',
          'data': jsonEncode({'id': '42'}),
        }),
      );
    await waiting;
    expect(watch.elapsedMilliseconds, lessThan(1000));
    expect(live.isLive, isTrue);
  });
}
