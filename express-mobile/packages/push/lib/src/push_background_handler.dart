import 'package:firebase_messaging/firebase_messaging.dart';

/// Message reçu application fermée ou en arrière-plan.
///
/// Vide : le système affiche lui-même la notification sur le canal indiqué par
/// le serveur, avec sa sonnerie.
@pragma('vm:entry-point')
Future<void> expressPushBackgroundHandler(RemoteMessage message) async {}
