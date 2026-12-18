import 'package:flutter_test/flutter_test.dart';
import 'package:greenhub/screens/dashboard_screen.dart';
import 'package:greenhub/screens/login_screen.dart';
import 'package:greenhub/screens/profile_screen.dart';
import 'package:greenhub/screens/registration_screen.dart';
import 'package:greenhub/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Розміри екранів у логічних пікселях (dp).
const _sizes = {
  'iPhone 8': Size(375, 667),
  'iPhone SE (landscape)': Size(667, 375),
  'Pixel 9': Size(412, 915),
  'Планшет 10"': Size(1280, 800),
};

const _screens = <String, Widget>{
  'LoginScreen': LoginScreen(),
  'RegistrationScreen': RegistrationScreen(),
  'DashboardScreen': DashboardScreen(),
  'ProfileScreen': ProfileScreen(),
};

void main() {
  for (final size in _sizes.entries) {
    for (final screen in _screens.entries) {
      testWidgets('${screen.key} без overflow на ${size.key}', (tester) async {
        tester.view.physicalSize = size.value;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(theme: AppTheme.light, home: screen.value),
        );
        await tester.pumpAndSettle();

        // RenderFlex overflow у тестах кидає виняток — його тут не має бути.
        expect(tester.takeException(), isNull);
      });
    }
  }
}
