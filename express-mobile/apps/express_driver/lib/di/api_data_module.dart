import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

import '../data/datasources/auth/api_auth_remote_data_source.dart';
import '../data/datasources/auth/auth_remote_data_source.dart';
import '../data/datasources/auth/mock_auth_remote_data_source.dart';
import '../data/datasources/job/api_dispatch_remote_data_source.dart';
import '../data/datasources/job/api_wallet_remote_data_source.dart';
import '../data/datasources/job/dispatch_remote_data_source.dart';
import '../data/datasources/job/geolocator_position_data_source.dart';
import '../data/datasources/job/mock_dispatch_remote_data_source.dart';
import '../data/datasources/job/mock_wallet_remote_data_source.dart';
import '../data/datasources/job/position_data_source.dart';
import '../data/datasources/job/wallet_remote_data_source.dart';
import '../data/local/session_store.dart';
import 'api_config.dart';
import 'bearer_token_interceptor.dart';

/// Accès au serveur Express : l'API réelle si `API_BASE_URL` est fournie,
/// sinon les simulacres.
@module
abstract class ApiDataModule {
  /// Trousseau de l'appareil.
  @lazySingleton
  FlutterSecureStorage get secureStorage => const FlutterSecureStorage();

  /// Client HTTP du serveur Express, jeton d'accès ajouté à chaque appel.
  @Named('api')
  @lazySingleton
  Dio api(SessionStore store) => Dio(
    BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 15),
      headers: const {'Accept': 'application/json'},
    ),
  )..interceptors.add(BearerTokenInterceptor(store));

  /// Authentification.
  @lazySingleton
  AuthRemoteDataSource authRemote(
    @Named('api') Dio api,
    MockAuthRemoteDataSource mock,
  ) => ApiConfig.hasServer ? ApiAuthRemoteDataSource(api) : mock;

  /// Position GPS de l'appareil.
  @lazySingleton
  PositionDataSource get position => const GeolocatorPositionDataSource();

  /// Distribution des courses.
  @lazySingleton
  DispatchRemoteDataSource dispatchRemote(
    @Named('api') Dio api,
    PositionDataSource position,
    MockDispatchRemoteDataSource mock,
  ) => ApiConfig.hasServer ? ApiDispatchRemoteDataSource(api, position) : mock;

  /// Crédit prépayé.
  @lazySingleton
  WalletRemoteDataSource walletRemote(
    @Named('api') Dio api,
    MockWalletRemoteDataSource mock,
  ) => ApiConfig.hasServer ? ApiWalletRemoteDataSource(api) : mock;
}
