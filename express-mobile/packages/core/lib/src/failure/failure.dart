import 'package:equatable/equatable.dart';

part 'active_order_limit_failure.dart';
part 'forbidden_failure.dart';
part 'insufficient_credit_failure.dart';
part 'invalid_code_failure.dart';
part 'network_failure.dart';
part 'not_found_failure.dart';
part 'offer_not_chosen_failure.dart';
part 'rate_limited_failure.dart';
part 'ride_closed_failure.dart';
part 'server_failure.dart';
part 'timeout_failure.dart';
part 'too_far_failure.dart';
part 'unauthorized_failure.dart';
part 'unknown_failure.dart';
part 'validation_failure.dart';

/// Échec métier exposé aux couches domain et presentation.
///
/// Aucune exception technique ne fuit : le `RepositoryImpl` convertit.
sealed class Failure extends Equatable {
  /// Crée un échec avec un [message] technique optionnel (jamais affiché tel quel).
  const Failure([this.message = '']);

  /// Détail technique, pour les logs uniquement.
  final String message;

  @override
  List<Object?> get props => [message];
}
