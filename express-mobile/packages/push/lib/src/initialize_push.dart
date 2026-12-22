import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'push_background_handler.dart';

/// Démarre Firebase avant `runApp`. Renvoie faux si Firebase est indisponible :
/// l'application s'ouvre quand même, sans notifications.
Future<bool> initializePush(FirebaseOptions options) async {
  try {
    await Firebase.initializeApp(options: options);
    FirebaseMessaging.onBackgroundMessage(expressPushBackgroundHandler);
    return true;
  } on Object catch (error) {
    debugPrint('Notifications indisponibles : $error');
    return false;
  }
}
