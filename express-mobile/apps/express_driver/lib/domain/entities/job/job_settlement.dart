import 'package:equatable/equatable.dart';

/// Décompte d'une course livrée : espèces encaissées, frais prélevés sur le crédit.
final class JobSettlement extends Equatable {
  /// Crée un décompte.
  const JobSettlement({required this.cashCollected, required this.commission});

  /// Espèces encaissées auprès du client, en FCFA.
  final int cashCollected;

  /// Frais Express déduits du crédit, en FCFA.
  final int commission;

  /// Gain net du livreur.
  int get netEarnings => cashCollected - commission;

  @override
  List<Object?> get props => [cashCollected, commission];
}
