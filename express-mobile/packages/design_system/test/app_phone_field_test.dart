import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart' show TextField;
import 'package:flutter_test/flutter_test.dart';

import 'pump_app.dart';

void main() {
  testWidgets('formate le numéro et plafonne à 10 chiffres', (tester) async {
    String? typed;
    await pumpApp(
      tester,
      AppPhoneField(
        value: '',
        placeholder: '07 08 09 10 11',
        onChanged: (v) => typed = v,
      ),
    );
    await tester.enterText(find.byType(TextField), '078761071699');
    expect(typed, '07 87 61 07 16');
  });
}
