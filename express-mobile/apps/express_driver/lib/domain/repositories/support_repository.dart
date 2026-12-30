import 'package:core/core.dart';

import '../entities/support/support_channel.dart';
import '../entities/support/support_contacts.dart';

/// Contact de l'équipe Express.
abstract interface class SupportRepository {
  /// Coordonnées réglées sur le serveur.
  Future<Result<SupportContacts>> readContacts();

  /// Ouvre l'application du téléphone adaptée à [channel] (appel, WhatsApp, courriel).
  Future<Result<void>> open(SupportChannel channel);
}
