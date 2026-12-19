import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

import '../data/datasources/auth/api_auth_remote_data_source.dart';
import '../data/datasources/auth/auth_remote_data_source.dart';
import '../data/datasources/auth/mock_auth_remote_data_source.dart';
import '../data/datasources/order/api_order_remote_data_source.dart';
import '../data/datasources/order/google_order_remote_data_source.dart';
import '../data/datasources/order/mock_order_remote_data_source.dart';
import '../data/datasources/order/order_remote_data_source.dart';
import '../data/datasources/ride/api_ride_remote_data_source.dart';
import '../data/datasources/ride/mock_ride_remote_data_source.dart';
import '../data/datasources/ride/ride_remote_data_source.dart';
import '../data/local/session_store.dart';
import 'api_config.dart';
import 'bearer_token_interceptor.dart';
import 'google_maps_config.dart';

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

  /// Lieux, devis et commande : l'API, sinon Google, sinon le simulacre complet.
  @lazySingleton
  OrderRemoteDataSource orderRemote(
    @Named('api') Dio api,
    Dio google,
    MockOrderRemoteDataSource mock,
  ) {
    if (ApiConfig.hasServer) return ApiOrderRemoteDataSource(api);
    return GoogleMapsConfig.hasKey
        ? GoogleOrderRemoteDataSource(google, GoogleMapsConfig.apiKey, mock)
        : mock;
  }

  /// Offres et suivi de la course.
  @lazySingleton
  RideRemoteDataSource rideRemote(
    @Named('api') Dio api,
    MockRideRemoteDataSource mock,
  ) => ApiConfig.hasServer ? ApiRideRemoteDataSource(api) : mock;
}
