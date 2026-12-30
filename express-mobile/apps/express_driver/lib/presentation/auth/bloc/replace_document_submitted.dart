part of 'replace_document_event.dart';

/// Le livreur envoie la nouvelle version d'un document.
final class ReplaceDocumentSubmitted extends ReplaceDocumentEvent {
  /// Crée l'événement.
  const ReplaceDocumentSubmitted(this.kind);

  /// Document concerné.
  final DocumentKind kind;

  @override
  List<Object?> get props => [kind];
}
