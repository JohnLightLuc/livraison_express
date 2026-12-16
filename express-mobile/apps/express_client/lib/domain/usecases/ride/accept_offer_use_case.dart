import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../repositories/ride_repository.dart';
import 'accept_offer_params.dart';

/// Accepte l'offre d'un livreur.
@injectable
class AcceptOfferUseCase implements UseCase<void, AcceptOfferParams> {
  /// Crée le cas d'usage.
  const AcceptOfferUseCase(this._repository);

  final RideRepository _repository;

  @override
  Future<Result<void>> call(AcceptOfferParams params) =>
      _repository.acceptOffer(orderId: params.orderId, offerId: params.offerId);
}
