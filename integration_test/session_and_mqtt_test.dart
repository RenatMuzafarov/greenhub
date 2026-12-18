import 'package:flutter_test/flutter_test.dart';
import 'package:greenhub/app/app_dependencies.dart';
import 'package:greenhub/app/greenhub_app.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers.dart';

/// Наскрізний сценарій Лаб. №4: реєстрація, показники з MQTT-брокера
/// в реальному часі, підтвердження виходу.
///
/// Перед запуском увімкніть імітатор: `python tools/sensor_publisher.py`.
/// Сесія після тесту залишається — так перевіряється автологін.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized().framePolicy =
      LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('MQTT-показники і підтвердження виходу', (t) async {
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
    await tapText(t, 'Створити акаунт', ms: 100);
    await checkpoint(t, 'm01_connecting');

    // Чекаємо на перші повідомлення від брокера.
    final deadline = DateTime.now().add(const Duration(seconds: 20));
    while (find.text('Очікування даних…').evaluate().isNotEmpty &&
        DateTime.now().isBefore(deadline)) {
      await settle(t, 500);
    }
    expect(find.text('MQTT онлайн'), findsOneWidget);
    expect(find.text('Очікування даних…'), findsNothing);
    await checkpoint(t, 'm02_live');

    for (final (name, type, zone) in const [
      ('Вентилятор №1', null, 'Зона А'),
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
      await tapText(t, 'Додати', ms: 300);
    }
    await settle(t, 3500);
    await checkpoint(t, 'm03_live_updated');

    await t.tap(find.text('ОК').first);
    await settle(t);
    await tapText(t, 'Вийти');
    expect(find.text('Вийти з акаунта?'), findsOneWidget);
    await checkpoint(t, 'm04_logout_confirm');
    await tapText(t, 'Скасувати');
    expect(find.text('Профіль'), findsWidgets);
    await settle(t, 1500);
  });
}
