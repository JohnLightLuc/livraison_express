import 'past_ride_model.dart';

/// Page de l'historique telle que renvoyée par l'API.
final class RideHistoryPageModel {
  /// Crée le modèle.
  const RideHistoryPageModel({
    required this.rides,
    required this.page,
    required this.lastPage,
  });

  /// Courses de la page.
  final List<PastRideModel> rides;

  /// Numéro de la page.
  final int page;

  /// Numéro de la dernière page.
  final int lastPage;
}
