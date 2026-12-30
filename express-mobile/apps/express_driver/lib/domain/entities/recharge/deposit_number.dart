import 'package:equatable/equatable.dart';

/// Numéro Mobile Money d'Express sur lequel faire un dépôt.
final class DepositNumber extends Equatable {
  /// Crée un numéro de dépôt.
  const DepositNumber({required this.label, required this.number});

  /// Nom de l'opérateur (ex. « Wave »).
  final String label;

  /// Numéro, au format international.
  final String number;

  @override
  List<Object?> get props => [label, number];
}
