import 'package:flutter_test/flutter_test.dart';
import 'package:greenhub/app/app_dependencies.dart';
import 'package:greenhub/app/greenhub_app.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Наскрізний сценарій Лаб. №3 на реальному пристрої/емуляторі:
/// реєстрація з валідацією, CRUD пристроїв, профіль, невдалий вхід.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized().framePolicy =
      LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('реєстрація, CRUD пристроїв, вихід і невдалий вхід', (t) async {
    await resetStorage();
    await t.pumpWidget(
      GreenHubApp(dependencies: await AppDependencies.create()),
    );
    await settle(t, 1200);
    await startRecording();
    await checkpoint(t, 'r00_login');

    await tapText(t, 'Зареєструватися');
    await enter(t, "Ім'я", 'Іван3');
    await enter(t, 'Email', 'ivan.mail.com');
    await enter(t, 'Пароль', '1234');
    await hideKeyboard(t);
    await tapText(t, 'Створити акаунт');
    await checkpoint(t, 'r01_register_invalid');

    await enter(t, "Ім'я", 'Олександр Коваль');
    await enter(t, 'Email', 'o.koval@greenhub.dev');
    await enter(t, 'Пароль', 'green2026');
    await enter(t, 'Повторіть пароль', 'green2026');
    await hideKeyboard(t);
    await checkpoint(t, 'r02_register_valid');
    await tapText(t, 'Створити акаунт', ms: 300);
    await checkpoint(t, 'r03_dashboard_empty');
    await settle(t, 3000);

    const devices = [
      ('Вентилятор №1', null, 'Зона А'),
      ('Крапельний полив', 'Насос поливу', 'Грядки 1–4'),
      ('Фітолампа LED', 'Фітолампа', 'Розсада'),
      ('Обігрівач ІЧ', 'Обігрівач', 'Зона Б'),
    ];
    for (final (i, (name, type, zone)) in devices.indexed) {
      await tapText(t, 'Пристрій');
      await enter(t, 'Назва', name);
      if (type != null) {
        await tapText(t, 'Вентилятор');
        await tapText(t, type);
      }
      await enter(t, 'Зона теплиці', zone);
      await hideKeyboard(t);
      if (i == 0) await checkpoint(t, 'r04_add_form');
      await tapText(t, 'Додати', ms: 300);
    }
    await settle(t, 3500);
    await t.tap(find.byType(Switch).at(1));
    await t.tap(find.byType(Switch).at(2));
    await t.drag(find.byType(Scrollable).first, const Offset(0, -900));
    await checkpoint(t, 'r05_devices_list');

    await tapText(t, 'Фітолампа LED');
    await enter(t, 'Назва', 'Фітолампа LED 60 Вт');
    await hideKeyboard(t);
    await checkpoint(t, 'r06_edit_form');
    await tapText(t, 'Зберегти', ms: 300);
    await checkpoint(t, 'r07_after_edit');
    await settle(t, 3000);

    await t.tap(find.byTooltip('Видалити').at(1));
    await settle(t);
    await checkpoint(t, 'r08_delete_confirm');
    await t.tap(find.widgetWithText(FilledButton, 'Видалити'));
    await settle(t, 300);
    await checkpoint(t, 'r09_after_delete');
    await settle(t, 3000);

    await t.tap(find.byTooltip('Профіль'));
    await settle(t);
    await checkpoint(t, 'r10_profile');
    await tapText(t, 'Вийти');
    await t.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Вийти'),
      ),
    );
    await settle(t);

    await enter(t, 'Email', 'o.koval@greenhub.dev');
    await enter(t, 'Пароль', 'wrongpass1');
    await hideKeyboard(t);
    await tapText(t, 'Увійти', ms: 300);
    await checkpoint(t, 'r11_login_failed');
    expect(find.text('Невірний email або пароль'), findsOneWidget);
  });
}
