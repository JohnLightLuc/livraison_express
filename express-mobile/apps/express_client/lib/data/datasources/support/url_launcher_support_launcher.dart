import 'package:injectable/injectable.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../domain/entities/support/support_channel.dart';
import 'support_launcher.dart';

/// Contact via les liens `tel:`, `https://wa.me/` et `mailto:`.
@LazySingleton(as: SupportLauncher)
class UrlLauncherSupportLauncher implements SupportLauncher {
  /// Crée l'ouvreur.
  const UrlLauncherSupportLauncher();

  @override
  Future<bool> launch(SupportChannel channel, String contact) {
    final uri = switch (channel) {
      SupportChannel.phone => Uri(scheme: 'tel', path: contact),
      SupportChannel.whatsapp => Uri.https(
        'wa.me',
        '/${contact.replaceAll(RegExp(r'\D'), '')}',
      ),
      SupportChannel.email => Uri(scheme: 'mailto', path: contact),
    };
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
