import 'package:flutter_test/flutter_test.dart';
import 'package:greenhub/app/app_routes.dart';
import 'package:greenhub/features/shared/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes/fake_repositories.dart';

const _sizes = {
  'iPhone 8': Size(375, 667),
  'iPhone SE (landscape)': Size(667, 375),
  'Pixel 9': Size(412, 915),
  'Планшет 10"': Size(1280, 800),
};

void main() {
  final routes = AppRoutes.table(fakeDependencies(signedIn: demoUser));
  for (final size in _sizes.entries) {
    for (final route in routes.entries) {
      testWidgets('${route.key} без overflow на ${size.key}', (tester) async {
        tester.view.physicalSize = size.value;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            home: Builder(builder: route.value),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
