import 'package:express_client/domain/entities/order/order_form_error.dart';
import 'package:express_client/domain/entities/order/place.dart';
import 'package:express_client/domain/usecases/order/validate_order_use_case.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const useCase = ValidateOrderUseCase();
  const a = Place(id: 'a', name: 'A', area: 'X', latitude: 0, longitude: 0);
  const b = Place(id: 'b', name: 'B', area: 'Y', latitude: 1, longitude: 1);

  test('trajet : incomplet, identique, valide', () {
    expect(useCase.route(pickup: a, dropoff: null), {
      OrderFormError.routeIncomplete,
    });
    expect(useCase.route(pickup: a, dropoff: a), {OrderFormError.sameAddress});
    expect(useCase.route(pickup: a, dropoff: b), isEmpty);
  });

  test('destinataire : 10 chiffres exigés', () {
    expect(useCase.recipient('0708'), {OrderFormError.recipientInvalid});
    expect(useCase.recipient('07 08 09 10 11'), isEmpty);
  });
}
