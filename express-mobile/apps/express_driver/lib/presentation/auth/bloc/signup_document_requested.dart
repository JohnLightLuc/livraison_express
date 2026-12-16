part of 'signup_event.dart';

/// Le livreur veut ajouter la photo d'un document (appareil photo ou galerie).
final class SignupDocumentRequested extends SignupEvent {
  /// Crée l'événement.
  const SignupDocumentRequested({required this.kind, required this.source});

  /// Document concerné.
  final DocumentKind kind;

  /// Origine de la photo.
  final PhotoSource source;

  @override
  List<Object?> get props => [kind, source];
}
