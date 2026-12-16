import 'package:equatable/equatable.dart';

import '../../../domain/entities/settings/theme_preference.dart';

/// Apparence courante de l'application.
final class ThemeState extends Equatable {
  /// Crée un état.
  const ThemeState({
    this.preference = ThemePreference.system,
    this.loaded = false,
  });

  /// Apparence choisie.
  final ThemePreference preference;

  /// Vrai quand l'apparence enregistrée a été lue.
  final bool loaded;

  @override
  List<Object?> get props => [preference, loaded];
}
