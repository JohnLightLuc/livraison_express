import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pump_app.dart';

void main() {
  testWidgets('affiche son libellé et déclenche onPressed', (tester) async {
    var taps = 0;
    await pumpApp(
      tester,
      AppButton(label: 'Continuer', onPressed: () => taps++),
    );
    expect(find.text('Continuer'), findsOneWidget);
    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();
    expect(taps, 1);
  });

  testWidgets('désactivé : aucun appel', (tester) async {
    await pumpApp(tester, const AppButton(label: 'Continuer', onPressed: null));
    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();
    expect(find.text('Continuer'), findsOneWidget);
  });

  testWidgets('chargement : spinner à la place du libellé, appuis bloqués', (
    tester,
  ) async {
    var taps = 0;
    await pumpApp(
      tester,
      AppButton(label: 'Continuer', isLoading: true, onPressed: () => taps++),
    );
    await tester.pump(AppDurations.base);
    expect(find.text('Continuer'), findsNothing);
    expect(find.byType(AppSpinner), findsOneWidget);
    await tester.tap(find.byType(AppButton));
    expect(taps, 0);
  });

  testWidgets('rend les quatre variantes en thème sombre', (tester) async {
    for (final v in AppButtonVariant.values) {
      await pumpApp(
        tester,
        AppButton(label: v.name, onPressed: () {}, variant: v),
        brightness: Brightness.dark,
      );
      expect(find.text(v.name), findsOneWidget);
    }
  });
}
