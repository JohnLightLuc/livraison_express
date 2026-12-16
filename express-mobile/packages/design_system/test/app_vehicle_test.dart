import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart' show Brightness;
import 'package:flutter_test/flutter_test.dart';

import 'pump_app.dart';

void main() {
  testWidgets('chaque véhicule se rend, clair et sombre', (tester) async {
    for (final b in [Brightness.light, Brightness.dark]) {
      for (final k in AppVehicleKind.values) {
        await pumpApp(
          tester,
          AppVehicleIllustration(kind: k, label: k.name),
          brightness: b,
        );
        expect(find.bySemanticsLabel(k.name), findsOneWidget);
      }
    }
  });

  testWidgets('la carte de choix répond au tap', (tester) async {
    var taps = 0;
    await pumpApp(
      tester,
      AppChoiceCard(
        label: 'Moto',
        selected: true,
        onPressed: () => taps++,
        illustration: const AppVehicleIllustration(
          kind: AppVehicleKind.moto,
          label: 'moto',
        ),
      ),
    );
    await tester.tap(find.text('Moto'));
    await tester.pumpAndSettle();
    expect(taps, 1);
  });
}
