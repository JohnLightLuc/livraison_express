part of 'signup_event.dart';

/// Le livreur renseigne la date d'expiration d'un document.
final class SignupDocumentExpirySet extends SignupEvent {
  /// Crée l'événement.
  const SignupDocumentExpirySet({required this.kind, required this.date});

  /// Document concerné.
  final DocumentKind kind;

  /// Date d'expiration.
  final DateTime date;

  @override
  List<Object?> get props => [kind, date];
}
