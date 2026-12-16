import 'package:core/core.dart';

import '../entities/support/support_channel.dart';

/// Contact de l'équipe Express.
abstract interface class SupportRepository {
  /// Ouvre l'application du téléphone adaptée à [channel] (appel, WhatsApp, courriel).
  Future<Result<void>> open(SupportChannel channel);
}
