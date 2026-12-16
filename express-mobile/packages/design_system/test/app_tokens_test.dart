import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('lerp aux extrémités redonne les jeux clair et sombre', () {
    expect(
      AppTokens.light.lerp(AppTokens.dark, 0).brand,
      AppTokens.light.brand,
    );
    expect(AppTokens.light.lerp(AppTokens.dark, 1).brand, AppTokens.dark.brand);
  });

  test('les thèmes portent les jetons', () {
    expect(AppTheme.light.extension<AppTokens>(), AppTokens.light);
    expect(AppTheme.dark.extension<AppTokens>(), AppTokens.dark);
  });
}
