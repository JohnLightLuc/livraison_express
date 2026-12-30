import 'package:design_system/design_system.dart';
import 'package:express_driver/presentation/dispatch/widgets/request_countdown_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'le délai de réponse n’est pas raccourci quand les animations sont réduites',
    (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      var expired = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: RequestCountdownBar(seconds: 20, onExpired: () => expired++),
          ),
        ),
      );

      await tester.pump(const Duration(seconds: 10));
      expect(expired, 0);

      await tester.pump(const Duration(seconds: 11));
      expect(expired, 1);
    },
  );
}
