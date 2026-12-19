import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Serveur factice par route : « METHOD chemin » → réponses successives.
class RoutedServer implements HttpClientAdapter {
  final Map<String, List<(int, Object)>> routes = {};
  final List<RequestOptions> requests = [];

  /// Programme les réponses de [route] ; la dernière se répète.
  void on(String route, Object body, {int status = 200}) =>
      (routes[route] ??= []).add((status, body));

  Dio dio() =>
      Dio(BaseOptions(baseUrl: 'http://test/api/v1/'))
        ..httpClientAdapter = this;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final queue = routes['${options.method} ${options.path}'];
    if (queue == null) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'route inconnue',
      );
    }
    final (status, body) = queue.length > 1 ? queue.removeAt(0) : queue.first;
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
