import 'package:injectable/injectable.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../domain/entities/support/support_channel.dart';
import 'support_contacts.dart';
import 'support_launcher.dart';

/// Contact via les liens `tel:`, `https://wa.me/` et `mailto:`.
@LazySingleton(as: SupportLauncher)
class UrlLauncherSupportLauncher implements SupportLauncher {
  /// Crée l'ouvreur.
  const UrlLauncherSupportLauncher();

  @override
  Future<bool> launch(SupportChannel channel) {
    final uri = switch (channel) {
      SupportChannel.phone => Uri(scheme: 'tel', path: SupportContacts.phone),
      SupportChannel.whatsapp => Uri.https(
        'wa.me',
        '/${SupportContacts.whatsapp}',
      ),
      SupportChannel.email => Uri(
        scheme: 'mailto',
        path: SupportContacts.email,
      ),
    };
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
