import 'package:dio/dio.dart';

import '../data/local/session_guard.dart';
import '../data/local/session_store.dart';

/// Ajoute le jeton d'accès de la session courante à chaque appel, et ferme la
/// session quand le serveur refuse ce jeton (401) : sans cela, l'application
/// continuerait d'interroger le serveur avec un jeton mort.
class BearerTokenInterceptor extends Interceptor {
  /// Crée l'intercepteur.
  BearerTokenInterceptor(this._store, this._guard);

  final SessionStore _store;
  final SessionGuard _guard;

  static const int _unauthorized = 401;
  static const String _header = 'Authorization';

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = (await _store.read())?.token;
    if (token != null) options.headers[_header] = 'Bearer $token';
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == _unauthorized) {
      final sent = err.requestOptions.headers[_header];
      final stored = await _store.read();
      final token = stored?.token;
      // Session sans jeton, ou jeton refusé. Un jeton remplacé entre-temps
      // (nouvelle connexion) n'est pas en cause.
      if (stored != null && (token == null || sent == 'Bearer $token')) {
        await _store.write(null);
        _guard.expire();
      }
    }
    handler.next(err);
  }
}
