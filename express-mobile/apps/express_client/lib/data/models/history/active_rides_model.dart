import 'past_ride_model.dart';

/// Courses en cours telles que renvoyées par l'API.
final class ActiveRidesModel {
  /// Crée le modèle.
  const ActiveRidesModel({required this.rides, required this.canOrder});

  /// Courses en cours.
  final List<PastRideModel> rides;

  /// Le client peut-il commander à nouveau.
  final bool canOrder;
}
