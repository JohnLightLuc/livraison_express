import 'package:equatable/equatable.dart';

/// Opérateur proposé pour payer dans l'application.
final class PaymentMethod extends Equatable {
  /// Crée un moyen de paiement.
  const PaymentMethod({required this.id, required this.label});

  /// Identifiant attendu par le serveur (ex. `wave`).
  final String id;

  /// Nom affiché.
  final String label;

  @override
  List<Object?> get props => [id, label];
}
