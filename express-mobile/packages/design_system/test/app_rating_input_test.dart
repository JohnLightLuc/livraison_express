import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pump_app.dart';

void main() {
  testWidgets('renvoie la note de l\'étoile touchée', (tester) async {
    int? picked;
    await pumpApp(
      tester,
      AppRatingInput(
        value: 0,
        onChanged: (v) => picked = v,
        starLabel: (s) => '$s étoiles',
      ),
    );
    await tester.tap(find.bySemanticsLabel('4 étoiles'));
    expect(picked, 4);
  });
}
