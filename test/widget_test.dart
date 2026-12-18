import 'package:flutter_test/flutter_test.dart';
import 'package:greenhub/main.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _enter(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(const Key('counterInput')), text);
  await tester.tap(find.byKey(const Key('applyButton')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('сценарій 1: число додається до лічильника', (tester) async {
    await tester.pumpWidget(const GreenHubApp());
    await _enter(tester, '5');
    await _enter(tester, '-2');
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('сценарій 2: Avada Kedavra обнуляє лічильник', (tester) async {
    await tester.pumpWidget(const GreenHubApp());
    await _enter(tester, '10');
    await _enter(tester, 'Avada Kedavra');
    expect(find.text('0'), findsOneWidget);
  });

  testWidgets('сценарій 3: невалідне введення не змінює стан', (tester) async {
    await tester.pumpWidget(const GreenHubApp());
    await _enter(tester, '4');
    await _enter(tester, '1.5');
    expect(find.text('4'), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
  });
}
