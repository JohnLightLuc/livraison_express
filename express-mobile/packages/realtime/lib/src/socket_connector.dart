import 'package:stream_channel/stream_channel.dart';

/// Ouvre la connexion websocket vers [uri] (remplaçable dans les tests).
typedef SocketConnector = StreamChannel<dynamic> Function(Uri uri);
