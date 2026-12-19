import 'dart:async';
import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'push_channel.dart';

/// Firebase Cloud Messaging : autorisation, jeton, canaux et affichage au premier plan.
class PushService {
  /// Crée le service ; [smallIcon] est une ressource `drawable` ou `mipmap` Android.
  PushService({
    this.channels = const [PushChannel.requests, PushChannel.updates],
    this.smallIcon = 'ic_stat_express',
    FirebaseMessaging? messaging,
    FlutterLocalNotificationsPlugin? local,
  }) : _messaging = messaging ?? FirebaseMessaging.instance,
       _local = local ?? FlutterLocalNotificationsPlugin();

  /// Canaux créés au premier démarrage.
  final List<PushChannel> channels;

  /// Petite icône des notifications Android.
  final String smallIcon;

  final FirebaseMessaging _messaging;
  final FlutterLocalNotificationsPlugin _local;
  final StreamController<Map<String, String>> _opened =
      StreamController.broadcast();
  final StreamController<Map<String, String>> _received =
      StreamController.broadcast();
  final List<StreamSubscription<Object?>> _subscriptions = [];
  bool _ready = false;

  static const int _apnsAttempts = 10;
  static const Duration _apnsWait = Duration(seconds: 1);

  /// Données des notifications touchées par l'utilisateur.
  Stream<Map<String, String>> get opened => _opened.stream;

  /// Données des messages reçus pendant que l'application est au premier plan.
  Stream<Map<String, String>> get received => _received.stream;

  /// Nouveau jeton quand Firebase le remplace.
  // API à jetons gardée : le serveur envoie par jeton FCM (message.token), et
  // l'envoi par identifiant d'installation demande un réglage natif à part.
  // ignore: deprecated_member_use
  Stream<String> get tokenRefreshes => _messaging.onTokenRefresh;

  /// `android` ou `ios`.
  String get platform =>
      defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android';

  /// Demande l'autorisation, prépare les canaux et renvoie le jeton de l'appareil.
  ///
  /// `null` si l'utilisateur refuse les notifications.
  Future<String?> start() async {
    final settings = await _messaging.requestPermission();
    if (settings.authorizationStatus == AuthorizationStatus.denied ||
        settings.authorizationStatus == AuthorizationStatus.notDetermined) {
      return null;
    }
    if (!_ready) {
      _ready = true;
      await _prepare();
    }
    if (!await _apnsReady()) return null;
    // ignore: deprecated_member_use, voir [tokenRefreshes].
    return _messaging.getToken();
  }

  /// Oublie le jeton : l'appareil ne reçoit plus rien jusqu'au prochain [start].
  Future<void> stop() async {
    // ignore: deprecated_member_use, voir [tokenRefreshes].
    await _messaging.deleteToken();
  }

  Future<void> _prepare() async {
    await _local.initialize(
      settings: InitializationSettings(
        android: AndroidInitializationSettings(smallIcon),
        iOS: const DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload == null || payload.isEmpty) return;
        _opened.add(
          (jsonDecode(payload) as Map<String, dynamic>).map(
            (k, v) => MapEntry(k, '$v'),
          ),
        );
      },
    );
    final android = _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    for (final channel in channels) {
      await android?.createNotificationChannel(
        AndroidNotificationChannel(
          channel.id,
          channel.name,
          description: channel.description,
          importance: Importance.max,
          sound: channel.ringtone
              ? const RawResourceAndroidNotificationSound(
                  PushChannel.ringtoneSound,
                )
              : null,
        ),
      );
    }
    // iOS affiche lui-même les notifications reçues au premier plan.
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
    _subscriptions
      ..add(FirebaseMessaging.onMessage.listen(_showInForeground))
      ..add(
        FirebaseMessaging.onMessageOpenedApp.listen(
          (m) => _opened.add(m.data.map((k, v) => MapEntry(k, '$v'))),
        ),
      );
    final initial = await _messaging.getInitialMessage();
    if (initial != null) {
      _opened.add(initial.data.map((k, v) => MapEntry(k, '$v')));
    }
  }

  /// Android n'affiche rien au premier plan : on montre la notification, avec sa sonnerie.
  Future<void> _showInForeground(RemoteMessage message) async {
    _received.add(message.data.map((k, v) => MapEntry(k, '$v')));
    final notification = message.notification;
    if (notification == null ||
        defaultTargetPlatform != TargetPlatform.android) {
      return;
    }
    final channel = channels.firstWhere(
      (c) => c.id == message.notification?.android?.channelId,
      orElse: () => PushChannel.updates,
    );
    await _local.show(
      id: message.hashCode,
      title: notification.title,
      body: notification.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channel.id,
          channel.name,
          channelDescription: channel.description,
          icon: smallIcon,
          importance: Importance.max,
          priority: Priority.high,
          sound: channel.ringtone
              ? const RawResourceAndroidNotificationSound(
                  PushChannel.ringtoneSound,
                )
              : null,
        ),
      ),
      payload: jsonEncode(message.data),
    );
  }

  /// iOS : le jeton Firebase n'existe qu'une fois le jeton Apple reçu.
  Future<bool> _apnsReady() async {
    if (defaultTargetPlatform != TargetPlatform.iOS) return true;
    for (var i = 0; i < _apnsAttempts; i++) {
      if (await _messaging.getAPNSToken() != null) return true;
      await Future<void>.delayed(_apnsWait);
    }
    return false;
  }
}
