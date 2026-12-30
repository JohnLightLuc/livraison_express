import 'package:injectable/injectable.dart';
import 'package:url_launcher/url_launcher.dart';

import 'navigation_launcher.dart';

/// Navigation Google Maps par lien universel : l'application Google Maps
/// l'ouvre directement en guidage, sinon le navigateur affiche l'itinéraire.
@LazySingleton(as: NavigationLauncher)
class GoogleMapsNavigationLauncher implements NavigationLauncher {
  /// Crée l'ouvreur.
  const GoogleMapsNavigationLauncher();

  /// Lien d'itinéraire Google Maps vers ([latitude], [longitude]).
  static Uri directions({
    required double latitude,
    required double longitude,
  }) => Uri.https('www.google.com', '/maps/dir/', {
    'api': '1',
    'destination': '$latitude,$longitude',
    'travelmode': 'driving',
    'dir_action': 'navigate',
  });

  @override
  Future<bool> navigate({
    required double latitude,
    required double longitude,
  }) => launchUrl(
    directions(latitude: latitude, longitude: longitude),
    mode: LaunchMode.externalApplication,
  );
}
