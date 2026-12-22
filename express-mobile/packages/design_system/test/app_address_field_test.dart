import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pump_app.dart';

void main() {
  testWidgets('un spinner remplace l\'icône pendant le chargement', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    Widget field({required bool loading}) => AppAddressField(
      controller: controller,
      icon: AppIcons.locate,
      hintText: 'Lieu de retrait',
      clearLabel: 'Effacer',
      onChanged: (_) {},
      isLoading: loading,
    );
    await pumpApp(tester, field(loading: true));
    expect(find.byType(AppSpinner), findsOneWidget);
    await pumpApp(tester, field(loading: false));
    await tester.pumpAndSettle();
    expect(find.byType(AppSpinner), findsNothing);
    expect(find.byIcon(AppIcons.locate), findsOneWidget);
  });
}
