part of 'replace_document_event.dart';

/// Le livreur renseigne la date d'expiration du nouveau document.
final class ReplaceDocumentExpirySet extends ReplaceDocumentEvent {
  /// Crée l'événement.
  const ReplaceDocumentExpirySet({required this.kind, required this.date});

  /// Document concerné.
  final DocumentKind kind;

  /// Date d'expiration.
  final DateTime date;

  @override
  List<Object?> get props => [kind, date];
}
