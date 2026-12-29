import 'package:equatable/equatable.dart';

/// Page de l'historique à charger.
final class LoadHistoryParams extends Equatable {
  /// Crée les paramètres ; [page] commence à 1.
  const LoadHistoryParams(this.page);

  /// Numéro de la page.
  final int page;

  @override
  List<Object?> get props => [page];
}
