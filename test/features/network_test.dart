import 'package:flutter_test/flutter_test.dart';
import 'package:greenhub/app/greenhub_app.dart';
import 'package:greenhub/data/mock/mock_sensor_repository.dart';
import 'package:greenhub/domain/models/sensor_reading.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes/fake_repositories.dart';

const _banner = "Немає з'єднання з Інтернетом · обмежений режим";

void main() {
  testWidgets('плашка зʼявляється і зникає разом із мережею', (t) async {
    final deps = fakeDependencies();
    await t.pumpWidget(GreenHubApp(dependencies: deps));
    await t.pumpAndSettle();
    expect(find.text(_banner), findsNothing);

    (deps.network as FakeNetworkMonitor).set(false);
    await t.pumpAndSettle();
    expect(find.text(_banner), findsOneWidget);

    (deps.network as FakeNetworkMonitor).set(true);
    await t.pumpAndSettle();
    expect(find.text(_banner), findsNothing);
  });

  testWidgets('вхід без Інтернету блокується', (t) async {
    final deps = fakeDependencies(online: false);
    await deps.auth.register(
      name: 'Ірина',
      email: 'ira@mail.com',
      password: 'a1b2c3d4',
    );
    await deps.auth.logout();
    await t.pumpWidget(GreenHubApp(dependencies: deps));
    await t.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'ira@mail.com',
    );
    await t.enterText(find.widgetWithText(TextFormField, 'Пароль'), 'a1b2c3d4');
    await t.tap(find.text('Увійти'));
    await t.pumpAndSettle();
    expect(find.textContaining('Перевірте мережу'), findsOneWidget);
    expect(await deps.auth.currentUser(), isNull);
  });

  testWidgets('автологін офлайн: головний екран + попередження', (t) async {
    final deps = fakeDependencies(signedIn: demoUser, online: false);
    await t.pumpWidget(
      GreenHubApp(dependencies: deps, initialRoute: '/dashboard'),
    );
    await t.pumpAndSettle();
    expect(find.text('Офлайн-режим'), findsOneWidget);
    // Автологін відкриває лише головний екран — без «Назад» на вхід.
    expect(find.byType(BackButton), findsNothing);
    expect(find.text(_banner), findsOneWidget);
  });

  testWidgets('нові показники з MQTT оновлюють картку', (t) async {
    final deps = fakeDependencies(signedIn: demoUser);
    await t.pumpWidget(
      GreenHubApp(dependencies: deps, initialRoute: '/dashboard'),
    );
    await t.pumpAndSettle();
    expect(find.text('MQTT онлайн'), findsOneWidget);

    (deps.sensors as MockSensorRepository).emit(SensorKind.temperature, 31.2);
    await t.pumpAndSettle();
    expect(find.text('31.2 °C'), findsOneWidget);
    expect(find.text('Поза нормою!'), findsOneWidget);
  });
}
