import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart' show Brightness;
import 'package:flutter_test/flutter_test.dart';

import 'pump_app.dart';

void main() {
  testWidgets('chaque scène se rend, claire et sombre', (tester) async {
    for (final b in [Brightness.light, Brightness.dark]) {
      for (final k in AppIllustrationKind.values) {
        await pumpApp(
          tester,
          AppIllustration(kind: k, label: k.name),
          brightness: b,
        );
        expect(find.bySemanticsLabel(k.name), findsOneWidget);
      }
    }
  });

  testWidgets("l'état vide affiche titre et indication", (tester) async {
    await pumpApp(
      tester,
      const AppEmptyState(
        illustration: AppIllustrationKind.orders,
        title: 'Titre',
        hint: 'Indication',
      ),
    );
    expect(find.text('Titre'), findsWidgets);
    expect(find.text('Indication'), findsOneWidget);
  });

  testWidgets('la tuile cochable bascule au tap', (tester) async {
    var value = false;
    await pumpApp(
      tester,
      AppCheckTile(
        label: 'Sac isotherme',
        checked: value,
        onChanged: (v) => value = v,
      ),
    );
    await tester.tap(find.text('Sac isotherme'));
    expect(value, isTrue);
  });
}
