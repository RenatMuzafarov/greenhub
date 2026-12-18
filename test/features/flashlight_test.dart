import 'package:flutter_test/flutter_test.dart';
import 'package:greenhub/app/greenhub_app.dart';
import 'package:greenhub/data/device/plugin_flashlight.dart';
import 'package:greenhub/domain/exceptions.dart';
import 'package:greenhub/features/dashboard/widgets/flashlight_easter_egg.dart';
import 'package:greenhub_flashlight/greenhub_flashlight_platform_interface.dart';
import 'package:greenhub_flashlight/src/unsupported_flashlight.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes/fake_repositories.dart';

void main() {
  testWidgets('пасхалка: довге натискання на листок вмикає ліхтарик', (
    t,
  ) async {
    final fakes = await setUpFakes(signedIn: demoUser);
    await t.pumpWidget(const GreenHubApp());
    await t.pumpAndSettle();
    expect(find.byIcon(Icons.flashlight_on), findsNothing);

    await t.tap(find.byKey(FlashlightEasterEgg.triggerKey));
    await t.pumpAndSettle();
    expect(fakes.flashlight.on, isFalse, reason: 'звичайний тап — нічого');

    await t.longPress(find.byKey(FlashlightEasterEgg.triggerKey));
    await t.pumpAndSettle();
    expect(fakes.flashlight.on, isTrue);
    expect(find.byIcon(Icons.flashlight_on), findsOneWidget);
  });

  testWidgets('немає спалаху → діалог, без краху', (t) async {
    final fakes = await setUpFakes(signedIn: demoUser);
    fakes.flashlight.supported = false;
    await t.pumpWidget(const GreenHubApp());
    await t.pumpAndSettle();
    await t.longPress(find.byKey(FlashlightEasterEgg.triggerKey));
    await t.pumpAndSettle();
    expect(find.text('Ліхтарик недоступний'), findsOneWidget);
    expect(find.text('Немає спалаху'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  test('адаптер плагіна: iOS/Web → UnsupportedFeatureException', () async {
    GreenhubFlashlightPlatform.instance = UnsupportedFlashlight();
    await expectLater(
      const PluginFlashlight().toggle(),
      throwsA(
        isA<UnsupportedFeatureException>().having(
          (e) => e.message,
          'message',
          contains('лише на Android'),
        ),
      ),
    );
  });
}
