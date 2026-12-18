import 'package:flutter_test/flutter_test.dart';
import 'package:greenhub/app/greenhub_app.dart';
import 'package:greenhub/features/dashboard/dashboard_screen.dart';
import 'package:greenhub/features/profile/profile_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes/fake_repositories.dart';

Future<void> _type(WidgetTester t, String label, String text) async {
  await t.enterText(find.widgetWithText(TextFormField, label), text);
}

void main() {
  testWidgets('валідація блокує реєстрацію з помилками', (tester) async {
    await tester.pumpWidget(GreenHubApp(dependencies: fakeDependencies()));
    await tester.tap(find.text('Зареєструватися'));
    await tester.pumpAndSettle();

    await _type(tester, "Ім'я", 'Ivan3');
    await _type(tester, 'Email', 'ivan.mail.com');
    await _type(tester, 'Пароль', '123');
    await tester.ensureVisible(find.text('Створити акаунт'));
    await tester.tap(find.text('Створити акаунт'));
    await tester.pumpAndSettle();

    expect(find.text("Ім'я не може містити цифр"), findsOneWidget);
    expect(find.text('Email має містити символ @'), findsOneWidget);
    expect(find.byType(DashboardScreen), findsNothing);
  });

  testWidgets('реєстрація → головний → профіль → вихід → логін', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(GreenHubApp(dependencies: fakeDependencies()));
    await tester.tap(find.text('Зареєструватися'));
    await tester.pumpAndSettle();
    await _type(tester, "Ім'я", 'Олена Шевчук');
    await _type(tester, 'Email', 'olena@mail.com');
    await _type(tester, 'Пароль', 'green2026');
    await _type(tester, 'Повторіть пароль', 'green2026');
    await tester.ensureVisible(find.text('Створити акаунт'));
    await tester.tap(find.text('Створити акаунт'));
    await tester.pumpAndSettle();
    expect(find.text('Привіт, Олена!'), findsOneWidget);

    await tester.tap(find.byTooltip('Профіль'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);
    await tester.ensureVisible(find.text('Вийти'));
    await tester.tap(find.text('Вийти'));
    await tester.pumpAndSettle();
    expect(find.text('Вийти з акаунта?'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Вийти'),
      ),
    );
    await tester.pumpAndSettle();

    await _type(tester, 'Email', 'olena@mail.com');
    await _type(tester, 'Пароль', 'wrong1234');
    await tester.tap(find.text('Увійти'));
    await tester.pumpAndSettle();
    expect(find.text('Невірний email або пароль'), findsOneWidget);
  });
}
