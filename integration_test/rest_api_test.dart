import 'package:flutter_test/flutter_test.dart';
import 'package:greenhub/app/app_dependencies.dart';
import 'package:greenhub/app/greenhub_app.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Наскрізний сценарій Лаб. №5: реєстрація і CRUD через REST API.
///
/// Потрібен запущений сервер: `cd backend && dart run bin/server.dart`.
/// Сесія після тесту залишається — далі перевіряється перезапуск
/// онлайн та офлайн (дані з кешу).
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized().framePolicy =
      LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('реєстрація та CRUD пристроїв через REST API', (t) async {
    await resetStorage();
    await t.pumpWidget(
      GreenHubApp(dependencies: await AppDependencies.create()),
    );
    await settle(t, 1200);
    await startRecording();

    await tapText(t, 'Зареєструватися');
    await enter(t, "Ім'я", 'Олександр Коваль');
    await enter(t, 'Email', 'o.koval@greenhub.dev');
    await enter(t, 'Пароль', 'green2026');
    await enter(t, 'Повторіть пароль', 'green2026');
    await hideKeyboard(t);
    await checkpoint(t, 'a01_register');
    await tapText(t, 'Створити акаунт', ms: 1500);
    expect(find.text('Привіт, Олександр!'), findsOneWidget);
    await checkpoint(t, 'a02_dashboard_api');

    for (final (name, type, zone) in const [
      ('Вентилятор №1', null, 'Зона А'),
      ('Крапельний полив', 'Насос поливу', 'Грядки 1–4'),
      ('Фітолампа LED', 'Фітолампа', 'Розсада'),
    ]) {
      await tapText(t, 'Пристрій');
      await enter(t, 'Назва', name);
      if (type != null) {
        await tapText(t, 'Вентилятор');
        await tapText(t, type);
      }
      await enter(t, 'Зона теплиці', zone);
      await hideKeyboard(t);
      await tapText(t, 'Додати', ms: 1200);
    }
    await t.tap(find.byType(Switch).at(2));
    await settle(t, 1200);
    await t.drag(find.byType(Scrollable).first, const Offset(0, -600));
    await settle(t, 1500);
    expect(find.text('Фітолампа LED'), findsOneWidget);
    await checkpoint(t, 'a03_devices_synced');
  });
}
