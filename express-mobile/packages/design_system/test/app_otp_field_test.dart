import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart' show TextField;
import 'package:flutter_test/flutter_test.dart';

import 'pump_app.dart';

void main() {
  testWidgets('affiche les chiffres saisis dans les premières cases', (
    tester,
  ) async {
    await pumpApp(tester, AppOtpField(code: '48', onChanged: (_) {}));
    await tester.pump(AppDurations.base);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('8'), findsOneWidget);
  });

  testWidgets('la secousse d\'erreur se joue sans exception', (tester) async {
    await pumpApp(
      tester,
      AppOtpField(code: '4821', hasError: true, onChanged: (_) {}),
    );
    await pumpApp(
      tester,
      AppOtpField(
        code: '4821',
        hasError: true,
        errorTick: 1,
        onChanged: (_) {},
      ),
    );
    await tester.pump(AppDurations.shake);
    expect(tester.takeException(), isNull);
  });

  testWidgets('la saisie au clavier remonte le code', (tester) async {
    String? typed;
    await pumpApp(tester, AppOtpField(code: '', onChanged: (v) => typed = v));
    await tester.enterText(find.byType(TextField), '4821');
    expect(typed, '4821');
  });
}
