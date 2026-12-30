import 'dart:developer';
import 'dart:ui' show Locale;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:realtime/realtime.dart';

import '../data/datasources/auth/api_auth_remote_data_source.dart';
import '../data/datasources/auth/auth_remote_data_source.dart';
import '../data/datasources/auth/mock_auth_remote_data_source.dart';
import '../data/datasources/config/api_config_remote_data_source.dart';
import '../data/datasources/config/config_remote_data_source.dart';
import '../data/datasources/config/mock_config_remote_data_source.dart';
import '../data/datasources/history/api_history_remote_data_source.dart';
import '../data/datasources/history/history_remote_data_source.dart';
import '../data/datasources/history/mock_history_remote_data_source.dart';
import '../data/datasources/job/api_dispatch_remote_data_source.dart';
import '../data/datasources/job/api_wallet_remote_data_source.dart';
import '../data/datasources/job/dispatch_remote_data_source.dart';
import '../data/datasources/job/geolocator_position_data_source.dart';
import '../data/datasources/job/mock_dispatch_remote_data_source.dart';
import '../data/datasources/job/mock_wallet_remote_data_source.dart';
import '../data/datasources/job/position_data_source.dart';
import '../data/datasources/job/wallet_remote_data_source.dart';
import '../data/datasources/live/live_updates_data_source.dart';
import '../data/datasources/live/polling_live_updates_data_source.dart';
import '../data/datasources/live/realtime_live_updates_data_source.dart';
import '../data/datasources/payment/api_payment_remote_data_source.dart';
import '../data/datasources/payment/mock_payment_remote_data_source.dart';
import '../data/datasources/payment/payment_remote_data_source.dart';
import '../data/datasources/push/api_device_remote_data_source.dart';
import '../data/datasources/push/device_remote_data_source.dart';
import '../data/datasources/push/firebase_push_data_source.dart';
import '../data/datasources/push/mock_device_remote_data_source.dart';
import '../data/datasources/push/push_data_source.dart';
import '../data/local/session_guard.dart';
import '../data/local/session_store.dart';
import '../l10n/generated/app_localizations.dart';
import 'api_config.dart';
import 'bearer_token_interceptor.dart';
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

  /// Position GPS de l'appareil.
  @lazySingleton
  PositionDataSource get position {
    final l10n = lookupAppLocalizations(const Locale('fr'));
    return GeolocatorPositionDataSource(
      noticeTitle: l10n.trackingNoticeTitle,
      noticeText: l10n.trackingNoticeText,
    );
  }

  /// Distribution des courses.
  @lazySingleton
  DispatchRemoteDataSource dispatchRemote(
    @Named('api') Dio api,
    PositionDataSource position,
    LiveUpdatesDataSource live,
    MockDispatchRemoteDataSource mock,
  ) => ApiConfig.hasServer
      ? ApiDispatchRemoteDataSource(api, position, live: live)
      : mock;

  /// Crédit prépayé.
  @lazySingleton
  WalletRemoteDataSource walletRemote(
    @Named('api') Dio api,
    LiveUpdatesDataSource live,
    MockWalletRemoteDataSource mock,
  ) => ApiConfig.hasServer ? ApiWalletRemoteDataSource(api, live: live) : mock;

  /// Réglages publics : contacts et moyens de recharge.
  @lazySingleton
  ConfigRemoteDataSource configRemote(
    @Named('api') Dio api,
    MockConfigRemoteDataSource mock,
  ) => ApiConfig.hasServer ? ApiConfigRemoteDataSource(api) : mock;

  /// Recharges payées dans l'application.
  @lazySingleton
  PaymentRemoteDataSource paymentRemote(
    @Named('api') Dio api,
    LiveUpdatesDataSource live,
    MockPaymentRemoteDataSource mock,
  ) => ApiConfig.hasServer ? ApiPaymentRemoteDataSource(api, live: live) : mock;

  /// Historique des courses.
  @lazySingleton
  HistoryRemoteDataSource historyRemote(
    @Named('api') Dio api,
    MockHistoryRemoteDataSource mock,
  ) => ApiConfig.hasServer ? ApiHistoryRemoteDataSource(api) : mock;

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
}
