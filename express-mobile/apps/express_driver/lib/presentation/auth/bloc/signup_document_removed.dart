part of 'signup_event.dart';

/// Le livreur retire la photo d'un document.
final class SignupDocumentRemoved extends SignupEvent {
  /// Crée l'événement.
  const SignupDocumentRemoved(this.kind);

  /// Document retiré.
  final DocumentKind kind;

  @override
  List<Object?> get props => [kind];
}
