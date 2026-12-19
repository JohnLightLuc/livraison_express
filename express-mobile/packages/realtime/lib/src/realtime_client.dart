import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:web_socket_channel/web_socket_channel.dart';

import 'channel_authorizer.dart';
import 'realtime_event.dart';
import 'socket_connector.dart';

/// Client websocket Reverb (protocole Pusher 7) : canaux privés, ping et
/// reconnexion automatique tant qu'un canal est suivi.
class RealtimeClient {
  /// Crée le client ; [uri] vise `ws(s)://hôte:port/app/<clé>`.
  RealtimeClient({
    required this.uri,
    required this.authorize,
    SocketConnector? connect,
    this.retryMin = const Duration(seconds: 1),
    this.retryMax = const Duration(seconds: 30),
  }) : _connect = connect ?? WebSocketChannel.connect;

  /// Adresse du serveur, paramètres du protocole compris.
  final Uri uri;

  /// Premier délai avant une reconnexion.
  final Duration retryMin;

  /// Délai maximal entre deux tentatives.
  final Duration retryMax;

  /// Signature des abonnements aux canaux privés.
  final ChannelAuthorizer authorize;

  final SocketConnector _connect;
  final Set<String> _channels = {};
  final StreamController<RealtimeEvent> _events = StreamController.broadcast();

  StreamSubscription<dynamic>? _socketSub;
  Sink<dynamic>? _sink;
  String? _socketId;
  Timer? _retry;
  Timer? _keepAlive;
  Duration _activity = const Duration(seconds: 30);
  int _attempts = 0;
  bool _closed = false;

  /// Événements des canaux suivis.
  Stream<RealtimeEvent> get events => _events.stream;

  /// Vrai quand la connexion est établie.
  bool get isConnected => _socketId != null;

  /// Construit l'adresse Reverb à partir de l'hôte, du port et de la clé publique.
  static Uri endpoint({
    required String host,
    required int port,
    required String key,
    bool secure = false,
  }) => Uri(
    scheme: secure ? 'wss' : 'ws',
    host: host,
    port: port,
    path: '/app/$key',
    queryParameters: const {
      'protocol': '7',
      'client': 'express-dart',
      'version': '1.0',
      'flash': 'false',
    },
  );

  /// Suit le canal privé [channel] (préfixe `private-` compris) ; se connecte au besoin.
  void subscribe(String channel) {
    if (_closed || !_channels.add(channel)) return;
    if (_socketId == null) {
      _open();
    } else {
      unawaited(_join(channel));
    }
  }

  /// Ne suit plus [channel] ; la connexion se ferme quand plus rien n'est suivi.
  void unsubscribe(String channel) {
    if (!_channels.remove(channel)) return;
    _send('pusher:unsubscribe', {'channel': channel});
    if (_channels.isEmpty) _disconnect();
  }

  /// Ferme définitivement le client.
  Future<void> close() async {
    _closed = true;
    _channels.clear();
    _disconnect();
    await _events.close();
  }

  void _open() {
    if (_closed || _sink != null || _channels.isEmpty) return;
    _retry?.cancel();
    try {
      final socket = _connect(uri);
      _sink = socket.sink;
      _socketSub = socket.stream.listen(
        _onMessage,
        onError: (Object _) => _lost(),
        onDone: _lost,
        cancelOnError: true,
      );
    } on Object {
      _lost();
    }
  }

  void _onMessage(dynamic raw) {
    _armKeepAlive();
    final Map<String, dynamic> message;
    try {
      message = jsonDecode('$raw') as Map<String, dynamic>;
    } on Object {
      return;
    }
    final event = '${message['event']}';
    final data = _decode(message['data']);
    switch (event) {
      case 'pusher:connection_established':
        _socketId = '${data['socket_id']}';
        _attempts = 0;
        final timeout = (data['activity_timeout'] as num?)?.toInt();
        if (timeout != null && timeout > 0) {
          _activity = Duration(seconds: timeout);
        }
        _armKeepAlive();
        for (final channel in _channels.toList()) {
          unawaited(_join(channel));
        }
      case 'pusher:ping':
        _send('pusher:pong', const {});
      case 'pusher:pong' || 'pusher:error':
        break;
      default:
        final channel = message['channel'] as String?;
        if (channel == null ||
            !_channels.contains(channel) ||
            event.startsWith('pusher')) {
          return;
        }
        _events.add(RealtimeEvent(name: event, channel: channel, data: data));
    }
  }

  Future<void> _join(String channel) async {
    final socketId = _socketId;
    if (socketId == null) return;
    try {
      final auth = await authorize(socketId, channel);
      // La connexion a pu changer pendant la signature.
      if (_socketId != socketId || !_channels.contains(channel)) return;
      _send('pusher:subscribe', {'channel': channel, 'auth': auth});
    } on Object {
      // Signature refusée (session expirée…) : le canal reste suivi et sera
      // retenté à la prochaine connexion.
    }
  }

  void _send(String event, Map<String, dynamic> data) {
    try {
      _sink?.add(jsonEncode({'event': event, 'data': data}));
    } on Object {
      _lost();
    }
  }

  /// Sans message pendant le délai d'activité, on vérifie que le lien tient.
  void _armKeepAlive() {
    _keepAlive?.cancel();
    if (_sink == null) return;
    _keepAlive = Timer(_activity, () => _send('pusher:ping', const {}));
  }

  void _lost() {
    _teardown();
    if (_closed || _channels.isEmpty) return;
    final factor = pow(2, min(_attempts, 5)).toInt();
    _attempts++;
    final wait = retryMin * factor;
    _retry = Timer(wait > retryMax ? retryMax : wait, _open);
  }

  void _disconnect() {
    _retry?.cancel();
    _teardown();
  }

  void _teardown() {
    _keepAlive?.cancel();
    final sub = _socketSub;
    final sink = _sink;
    _socketSub = null;
    _sink = null;
    _socketId = null;
    unawaited(sub?.cancel());
    try {
      sink?.close();
    } on Object {
      // Déjà fermée.
    }
  }

  /// Pusher envoie `data` en texte JSON ; Reverb parfois en objet.
  static Map<String, dynamic> _decode(Object? data) {
    if (data is Map<String, dynamic>) return data;
    if (data is String && data.isNotEmpty) {
      try {
        final decoded = jsonDecode(data);
        if (decoded is Map<String, dynamic>) return decoded;
      } on Object {
        return const {};
      }
    }
    return const {};
  }
}
