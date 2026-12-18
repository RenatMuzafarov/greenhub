import 'package:flutter_test/flutter_test.dart';
import 'package:greenhub/features/dashboard/dashboard_screen.dart';
import 'package:greenhub/features/shared/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes/fake_repositories.dart';

void main() {
  testWidgets('додавання, редагування та видалення пристрою', (tester) async {
    tester.view.physicalSize = const Size(412, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final deps = fakeDependencies(signedIn: demoUser);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: DashboardScreen(
          auth: deps.auth,
          devices: deps.devices,
          sensors: deps.sensors,
          network: deps.network,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Пристроїв ще немає'), findsOneWidget);

    await tester.tap(find.text('Пристрій'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Назва'),
      'Помпа',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Зона теплиці'),
      'Грядка 1',
    );
    await tester.tap(find.text('Додати'));
    await tester.pumpAndSettle();
    expect(find.text('Помпа'), findsOneWidget);

    await tester.tap(find.text('Помпа'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Назва'),
      'Помпа 2',
    );
    await tester.tap(find.text('Зберегти'));
    await tester.pumpAndSettle();
    expect(find.text('Помпа 2'), findsOneWidget);

    await tester.tap(find.byTooltip('Видалити'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Видалити'));
    await tester.pumpAndSettle();
    expect(find.text('Помпа 2'), findsNothing);
    expect(find.text('Пристроїв ще немає'), findsOneWidget);
  });
}
