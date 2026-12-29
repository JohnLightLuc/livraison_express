import 'package:dio/dio.dart';

import '../data/local/session_store.dart';

/// Ajoute le jeton d'accès de la session courante à chaque appel.
class BearerTokenInterceptor extends Interceptor {
  /// Crée l'intercepteur.
  BearerTokenInterceptor(this._store);

  final SessionStore _store;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = (await _store.read())?.token;
    if (token != null) options.headers['Authorization'] = 'Bearer $token';
    handler.next(options);
  }
}
