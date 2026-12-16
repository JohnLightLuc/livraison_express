part of 'theme_event.dart';

/// L'utilisateur choisit une apparence.
final class ThemePreferenceSelected extends ThemeEvent {
  /// Crée l'événement.
  const ThemePreferenceSelected(this.preference);

  /// Apparence choisie.
  final ThemePreference preference;

  @override
  List<Object?> get props => [preference];
}
