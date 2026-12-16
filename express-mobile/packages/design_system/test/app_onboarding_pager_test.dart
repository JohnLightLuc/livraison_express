import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pump_app.dart';

void main() {
  AppOnboardingSlide slide(String title) => AppOnboardingSlide(
    title: title,
    body: 'Texte $title',
    tint: const Color(0xFFEEEEEE),
    sceneBuilder: (context, delta) =>
        AppParallaxLayer(delta: delta, depth: 0.3, child: Text('scène $title')),
  );

  Future<void> pump(WidgetTester tester, VoidCallback onFinished) => pumpApp(
    tester,
    SizedBox(
      width: 400,
      height: 800,
      child: AppOnboardingPager(
        slides: [slide('A'), slide('B')],
        skipLabel: 'Passer',
        nextLabel: 'Suivant',
        startLabel: 'Commencer',
        onFinished: onFinished,
      ),
    ),
  );

  testWidgets('Suivant fait défiler, Commencer termine', (tester) async {
    var finished = 0;
    await pump(tester, () => finished++);
    expect(find.text('Suivant'), findsOneWidget);
    await tester.tap(find.text('Suivant'));
    await tester.pump(AppDurations.page);
    await tester.pump(AppDurations.page);
    expect(find.text('Commencer'), findsOneWidget);
    await tester.tap(find.text('Commencer'));
    expect(finished, 1);
  });

  testWidgets('Passer termine tout de suite', (tester) async {
    var finished = 0;
    await pump(tester, () => finished++);
    await tester.tap(find.text('Passer'));
    expect(finished, 1);
  });
}
