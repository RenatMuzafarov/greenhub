import 'package:flutter_test/flutter_test.dart';
import 'package:greenhub/app/greenhub_app.dart';
import 'package:greenhub/screens/dashboard_screen.dart';
import 'package:greenhub/screens/login_screen.dart';
import 'package:greenhub/screens/profile_screen.dart';
import 'package:greenhub/screens/registration_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('вхід → головний → профіль → вихід', (tester) async {
    await tester.pumpWidget(const GreenHubApp());
    expect(find.byType(LoginScreen), findsOneWidget);

    await tester.tap(find.text('Увійти'));
    await tester.pumpAndSettle();
    expect(find.byType(DashboardScreen), findsOneWidget);

    await tester.tap(find.byTooltip('Профіль'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);

    await tester.ensureVisible(find.text('Вийти'));
    await tester.tap(find.text('Вийти'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(DashboardScreen), findsNothing);
  });

  testWidgets('вхід → реєстрація → назад', (tester) async {
    await tester.pumpWidget(const GreenHubApp());
    await tester.tap(find.text('Зареєструватися'));
    await tester.pumpAndSettle();
    expect(find.byType(RegistrationScreen), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
