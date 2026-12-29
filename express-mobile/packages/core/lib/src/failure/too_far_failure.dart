part of 'failure.dart';

/// Action refusée car l'utilisateur est trop loin du lieu attendu (ex. livrer
/// à plus de [maximumMeters] de la destination).
final class TooFarFailure extends Failure {
  /// Crée l'échec.
  const TooFarFailure({
    required this.distanceMeters,
    required this.maximumMeters,
  });

  /// Distance actuelle, en mètres.
  final int distanceMeters;

  /// Distance maximale acceptée, en mètres.
  final int maximumMeters;

  @override
  List<Object?> get props => [...super.props, distanceMeters, maximumMeters];
}
