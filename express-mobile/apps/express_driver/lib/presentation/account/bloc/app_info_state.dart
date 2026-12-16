import 'package:equatable/equatable.dart';

import '../../../domain/entities/settings/app_version.dart';

/// État de l'écran « À propos ».
final class AppInfoState extends Equatable {
  /// Crée un état.
  const AppInfoState({this.version});

  /// Version installée, une fois lue.
  final AppVersion? version;

  @override
  List<Object?> get props => [version];
}
