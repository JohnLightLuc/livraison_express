import 'package:equatable/equatable.dart';

import '../../entities/auth/photo_source.dart';

/// Paramètres de capture d'une photo de document.
final class PickPhotoParams extends Equatable {
  /// Crée les paramètres.
  const PickPhotoParams({required this.source, this.frontCamera = false});

  /// Origine de la photo.
  final PhotoSource source;

  /// Vrai pour utiliser la caméra frontale (photo de profil).
  final bool frontCamera;

  @override
  List<Object?> get props => [source, frontCamera];
}
