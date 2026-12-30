part of 'replace_document_event.dart';

/// Le livreur veut une nouvelle photo du document refusé.
final class ReplaceDocumentPhotoRequested extends ReplaceDocumentEvent {
  /// Crée l'événement.
  const ReplaceDocumentPhotoRequested({
    required this.kind,
    required this.source,
  });

  /// Document concerné.
  final DocumentKind kind;

  /// Origine de la photo.
  final PhotoSource source;

  @override
  List<Object?> get props => [kind, source];
}
