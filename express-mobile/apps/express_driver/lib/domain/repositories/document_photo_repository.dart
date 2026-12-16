import 'package:core/core.dart';

import '../entities/auth/photo_source.dart';

/// Capture ou sélection de la photo d'un document.
abstract interface class DocumentPhotoRepository {
  /// Photo choisie par l'utilisateur ; `null` s'il annule. [frontCamera] pour un selfie.
  Future<Result<String?>> pick({
    required PhotoSource source,
    required bool frontCamera,
  });
}
