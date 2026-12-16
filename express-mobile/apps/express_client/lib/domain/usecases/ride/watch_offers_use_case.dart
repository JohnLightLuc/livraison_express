import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../entities/ride/driver_offer.dart';
import '../../repositories/ride_repository.dart';
import 'watch_offers_params.dart';

/// Flux des offres de livreurs pour une commande.
@injectable
class WatchOffersUseCase {
  /// Crée le cas d'usage.
  const WatchOffersUseCase(this._repository);

  final RideRepository _repository;

  /// Écoute les offres.
  Stream<Result<List<DriverOffer>>> call(WatchOffersParams params) =>
      _repository.watchOffers(orderId: params.orderId, price: params.price);
}
