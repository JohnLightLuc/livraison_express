import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../entities/order/order_form_error.dart';
import '../../entities/order/place.dart';

/// Valide localement la saisie d'une commande avant tout appel réseau.
@injectable
class ValidateOrderUseCase {
  /// Crée le cas d'usage.
  const ValidateOrderUseCase();

  /// Erreurs de l'étape « trajet » ; ensemble vide si tout est valide.
  Set<OrderFormError> route({required Place? pickup, required Place? dropoff}) {
    if (pickup == null || dropoff == null) {
      return const {OrderFormError.routeIncomplete};
    }
    if (pickup.id == dropoff.id) return const {OrderFormError.sameAddress};
    return const {};
  }

  /// Erreurs de l'étape « livraison » : numéro du destinataire.
  Set<OrderFormError> recipient(String phone) => isValidCiPhone(phone)
      ? const {}
      : const {OrderFormError.recipientInvalid};
}
