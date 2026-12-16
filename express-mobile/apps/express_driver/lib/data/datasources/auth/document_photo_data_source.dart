import '../../../domain/entities/auth/photo_source.dart';

/// Accès à l'appareil photo et à la galerie.
abstract interface class DocumentPhotoDataSource {
  /// Chemin du fichier choisi, ou `null` si l'utilisateur annule.
  Future<String?> pick({
    required PhotoSource source,
    required bool frontCamera,
  });
}
