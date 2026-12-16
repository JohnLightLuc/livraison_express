import 'package:equatable/equatable.dart';

/// Paramètres d'acceptation d'une demande.
final class AcceptJobParams extends Equatable {
  /// Crée les paramètres.
  const AcceptJobParams({required this.requestId, required this.price});

  /// Demande acceptée.
  final String requestId;

  /// Prix accepté ou proposé en contre-offre, en FCFA.
  final int price;

  @override
  List<Object?> get props => [requestId, price];
}
