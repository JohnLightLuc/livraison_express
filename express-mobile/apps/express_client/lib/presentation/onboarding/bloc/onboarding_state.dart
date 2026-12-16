import 'package:equatable/equatable.dart';

/// État de l'introduction de l'application.
final class OnboardingState extends Equatable {
  /// Crée un état.
  const OnboardingState({this.seen = false, this.loaded = false});

  /// Vrai si l'introduction a déjà été vue.
  final bool seen;

  /// Vrai quand l'état enregistré a été lu.
  final bool loaded;

  @override
  List<Object?> get props => [seen, loaded];
}
