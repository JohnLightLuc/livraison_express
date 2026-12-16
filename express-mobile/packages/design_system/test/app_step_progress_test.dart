import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pump_app.dart';

void main() {
  testWidgets('se met à jour quand l\'étape change', (tester) async {
    await pumpApp(tester, const AppStepProgress(current: 1, total: 2));
    await pumpApp(tester, const AppStepProgress(current: 2, total: 2));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
