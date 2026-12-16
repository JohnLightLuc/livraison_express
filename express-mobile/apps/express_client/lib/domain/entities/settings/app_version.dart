import 'package:equatable/equatable.dart';

/// Version installée de l'application.
final class AppVersion extends Equatable {
  /// Crée une version.
  const AppVersion({required this.name, required this.build});

  /// Numéro de version affiché (ex. `0.1.0`).
  final String name;

  /// Numéro de build.
  final String build;

  @override
  List<Object?> get props => [name, build];
}
