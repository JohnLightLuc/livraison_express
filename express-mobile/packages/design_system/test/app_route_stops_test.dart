import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pump_app.dart';

void main() {
  testWidgets('affiche le retrait puis la livraison', (tester) async {
    await pumpApp(
      tester,
      const AppRouteStops(pickup: 'Plateau', dropoff: 'Angré 8e tranche'),
    );
    expect(find.text('Plateau'), findsOneWidget);
    expect(find.text('Angré 8e tranche'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Plateau')).dy,
      lessThan(tester.getTopLeft(find.text('Angré 8e tranche')).dy),
    );
  });
}
