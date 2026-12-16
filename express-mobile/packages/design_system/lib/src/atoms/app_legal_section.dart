/// Section d'un texte juridique : titre et paragraphe.
class AppLegalSection {
  /// Crée une section.
  const AppLegalSection({required this.title, required this.body});

  /// Titre de la section.
  final String title;

  /// Texte de la section.
  final String body;
}
