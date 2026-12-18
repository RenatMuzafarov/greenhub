import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Наскрізний сценарій Лаб. №6: той самий функціонал, але весь стан —
/// у кубітах (валідація форм, видимість пароля, CRUD, профіль, вихід).
///
/// Потрібні сервер (`backend`) та імітатор датчиків (`tools`).
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized().framePolicy =
      LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('кубіти: форми, CRUD, профіль, вихід', (t) async {
    await resetStorage();
    await launchApp(t);
    await settle(t, 1200);
    await startRecording();
    await checkpoint(t, 's01_login');

    await tapText(t, 'Зареєструватися');
    await enter(t, "Ім'я", 'Марія1');
    await enter(t, 'Email', 'maria@');
    await enter(t, 'Пароль', '1234');
    await enter(t, 'Повторіть пароль', '12345');
    await hideKeyboard(t);
    await tapText(t, 'Створити акаунт');
    await checkpoint(t, 's02_validation');

    await enter(t, "Ім'я", 'Марія Шевченко');
    await enter(t, 'Email', 'm.shevchenko@greenhub.dev');
    await enter(t, 'Пароль', 'teplytsia7');
    await enter(t, 'Повторіть пароль', 'teplytsia7');
    await hideKeyboard(t);
    await t.tap(find.byTooltip('Показати пароль').first);
    await settle(t);
    await checkpoint(t, 's03_valid_form');
    await tapText(t, 'Створити акаунт', ms: 2500);
    expect(find.text('Привіт, Марія!'), findsOneWidget);
    await checkpoint(t, 's04_dashboard');

    for (final (name, type, zone) in const [
      ('Обігрівач ІЧ', 'Обігрівач', 'Зона Б'),
      ('Вентилятор №2', null, 'Розсада'),
    ]) {
      await tapText(t, 'Пристрій');
      await enter(t, 'Назва', name);
      if (type != null) {
        await tapText(t, 'Вентилятор');
        await tapText(t, type);
      }
      await enter(t, 'Зона теплиці', zone);
      await hideKeyboard(t);
      await tapText(t, 'Додати', ms: 400);
    }
    await checkpoint(t, 's05_added');
    await settle(t, 3000);

    await tapText(t, 'Вентилятор №2');
    await enter(t, 'Назва', 'Вентилятор витяжний');
    await hideKeyboard(t);
    await checkpoint(t, 's06_edit_form');
    await tapText(t, 'Зберегти', ms: 800);
    await t.tap(find.byType(Switch).first);
    await settle(t, 3000);
    await t.drag(find.byType(Scrollable).first, const Offset(0, -500));
    await settle(t, 800);
    await checkpoint(t, 's07_updated');

    await t.tap(find.text('МШ').first);
    await settle(t);
    await tapText(t, 'Редагувати профіль');
    await t.enterText(
      find.widgetWithText(TextFormField, "Ім'я"),
      'Марія Шевченко-Коваль',
    );
    await settle(t);
    await checkpoint(t, 's08_rename');
    await tapText(t, 'Зберегти', ms: 300);
    await checkpoint(t, 's09_renamed');
    await settle(t, 2500);

    await tapText(t, 'Вийти');
    await checkpoint(t, 's10_logout_confirm');
    await t.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Вийти'),
      ),
    );
    await settle(t, 1200);
    expect(find.text('Вхід'), findsOneWidget);
    await checkpoint(t, 's11_logged_out');
  });
}
