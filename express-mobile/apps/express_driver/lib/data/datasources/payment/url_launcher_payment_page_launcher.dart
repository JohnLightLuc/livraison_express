import 'package:injectable/injectable.dart';
import 'package:url_launcher/url_launcher.dart';

import 'payment_page_launcher.dart';

/// Page de paiement dans le navigateur, qui sait ouvrir l'application de l'opérateur.
@LazySingleton(as: PaymentPageLauncher)
class UrlLauncherPaymentPageLauncher implements PaymentPageLauncher {
  /// Crée l'ouvreur.
  const UrlLauncherPaymentPageLauncher();

  @override
  Future<bool> open(String url) =>
      launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
}
