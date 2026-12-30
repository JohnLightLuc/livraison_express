import 'package:equatable/equatable.dart';

import 'document_kind.dart';

/// Nouvelle version d'un document refusé.
final class DocumentReplacement extends Equatable {
  /// Crée le remplacement.
  const DocumentReplacement({
    required this.kind,
    required this.photoPath,
    this.expiry,
  });

  /// Document remplacé.
  final DocumentKind kind;

  /// Fichier local de la nouvelle photo.
  final String photoPath;

  /// Date d'expiration, pour les documents qui en ont une.
  final DateTime? expiry;

  @override
  List<Object?> get props => [kind, photoPath, expiry];
}
