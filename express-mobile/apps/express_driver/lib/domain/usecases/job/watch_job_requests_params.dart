import 'package:equatable/equatable.dart';

/// Paramètres de l'écoute des demandes de course.
final class WatchJobRequestsParams extends Equatable {
  /// Crée les paramètres.
  const WatchJobRequestsParams({required this.insulatedBag});

  /// Vrai si le livreur a un sac isotherme : il reçoit aussi les demandes qui en exigent un.
  final bool insulatedBag;

  @override
  List<Object?> get props => [insulatedBag];
}
