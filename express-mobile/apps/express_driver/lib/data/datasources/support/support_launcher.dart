import '../../../domain/entities/support/support_channel.dart';

/// Ouverture des applications de contact du téléphone.
abstract interface class SupportLauncher {
  /// Lance [channel] ; renvoie `false` si aucune application ne peut le traiter.
  Future<bool> launch(SupportChannel channel);
}
