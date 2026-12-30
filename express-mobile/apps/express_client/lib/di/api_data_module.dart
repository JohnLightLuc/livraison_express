import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:realtime/realtime.dart';

import '../data/datasources/auth/api_auth_remote_data_source.dart';
import '../data/datasources/auth/auth_remote_data_source.dart';
import '../data/datasources/auth/mock_auth_remote_data_source.dart';
import '../data/datasources/history/api_history_remote_data_source.dart';
import '../data/datasources/history/history_remote_data_source.dart';
import '../data/datasources/history/mock_history_remote_data_source.dart';
import '../data/datasources/live/live_updates_data_source.dart';
import '../data/datasources/live/polling_live_updates_data_source.dart';
import '../data/datasources/live/realtime_live_updates_data_source.dart';
import '../data/datasources/order/api_order_remote_data_source.dart';
import '../data/datasources/order/google_order_remote_data_source.dart';
import '../data/datasources/order/mock_order_remote_data_source.dart';
import '../data/datasources/order/order_remote_data_source.dart';
import '../data/datasources/push/api_device_remote_data_source.dart';
import '../data/datasources/push/device_remote_data_source.dart';
import '../data/datasources/push/firebase_push_data_source.dart';
import '../data/datasources/push/mock_device_remote_data_source.dart';
import '../data/datasources/push/push_data_source.dart';
import '../data/datasources/ride/api_ride_remote_data_source.dart';
import '../data/datasources/ride/mock_ride_remote_data_source.dart';
import '../data/datasources/ride/ride_remote_data_source.dart';
import '../data/datasources/support/api_support_remote_data_source.dart';
import '../data/datasources/support/mock_support_remote_data_source.dart';
import '../data/datasources/support/support_remote_data_source.dart';
import '../data/local/session_guard.dart';
import '../data/local/session_store.dart';
import 'api_config.dart';
import 'bearer_token_interceptor.dart';
import 'google_maps_config.dart';
import 'realtime_config.dart';

/// Accès au serveur Express : l'API réelle si `API_BASE_URL` est fournie,
/// sinon les simulacres.
@module
abstract class ApiDataModule {
  /// Trousseau de l'appareil.
  @lazySingleton
  FlutterSecureStorage get secureStorage => const FlutterSecureStorage();

  /// Client HTTP du serveur Express, jeton d'accès ajouté à chaque appel.
  ///
  /// En debug, requêtes, réponses et erreurs sont tracées dans la console
  /// (canal `HTTP`). Les en-têtes ne le sont pas : ils portent le jeton d'accès.
  @Named('api')
  @lazySingleton
  Dio api(SessionStore store, SessionGuard guard) {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: const Duration(seconds: 8),
        receiveTimeout: const Duration(seconds: 15),
        headers: const {'Accept': 'application/json'},
      ),
    )..interceptors.add(BearerTokenInterceptor(store, guard));
    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          requestHeader: false,
          requestBody: true,
          responseHeader: false,
          responseBody: true,
          logPrint: (object) => log(object.toString(), name: 'HTTP'),
        ),
      );
    }
    return dio;
  }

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
    LiveUpdatesDataSource live,
    MockRideRemoteDataSource mock,
  ) => ApiConfig.hasServer ? ApiRideRemoteDataSource(api, live: live) : mock;

  /// Historique des courses.
  @lazySingleton
  HistoryRemoteDataSource historyRemote(
    @Named('api') Dio api,
    LiveUpdatesDataSource live,
    MockHistoryRemoteDataSource mock,
  ) => ApiConfig.hasServer ? ApiHistoryRemoteDataSource(api, live: live) : mock;

  /// Notifications push du téléphone.
  @lazySingleton
  PushDataSource get push => FirebasePushDataSource();

  /// Réveil des relectures : Reverb et push au premier plan, sinon simple délai.
  @lazySingleton
  LiveUpdatesDataSource liveUpdates(
    @Named('api') Dio api,
    SessionStore store,
    PushDataSource push,
  ) => ApiConfig.hasServer && RealtimeConfig.isEnabled
      ? RealtimeLiveUpdatesDataSource(
          endpoint: RealtimeClient.endpoint(
            host: RealtimeConfig.host,
            port: RealtimeConfig.port,
            key: RealtimeConfig.key,
            secure: RealtimeConfig.scheme == 'https',
          ),
          api: api,
          store: store,
          push: push,
        )
      : const PollingLiveUpdatesDataSource();

  /// Téléphones enregistrés pour les notifications.
  @lazySingleton
  DeviceRemoteDataSource deviceRemote(
    @Named('api') Dio api,
    MockDeviceRemoteDataSource mock,
  ) => ApiConfig.hasServer ? ApiDeviceRemoteDataSource(api) : mock;

  /// Coordonnées de l'équipe Express.
  @lazySingleton
  SupportRemoteDataSource supportRemote(
    @Named('api') Dio api,
    MockSupportRemoteDataSource mock,
  ) => ApiConfig.hasServer ? ApiSupportRemoteDataSource(api) : mock;
}
