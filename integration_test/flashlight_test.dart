import 'package:flutter_test/flutter_test.dart';
import 'package:greenhub/features/dashboard/widgets/flashlight_easter_egg.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Наскрізний сценарій Лаб. №7: прихований тригер ліхтарика (власний
/// нативний плагін `greenhub_flashlight`).
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized().framePolicy =
      LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('довге натискання на листок перемикає ліхтарик', (t) async {
    await resetStorage();
    await launchApp(t);
    await settle(t, 1200);
    await startRecording();

    await enter(t, 'Email', 'm.shevchenko@greenhub.dev');
    await enter(t, 'Пароль', 'teplytsia7');
    await hideKeyboard(t);
    await tapText(t, 'Увійти', ms: 3000);
    await checkpoint(t, 'l01_dashboard');

    final trigger = find.byKey(FlashlightEasterEgg.triggerKey);
    await t.tap(trigger);
    await settle(t, 1000);
    expect(find.byIcon(Icons.flashlight_on), findsNothing);

    await t.longPress(trigger);
    await settle(t, 1500);
    expect(find.byIcon(Icons.flashlight_on), findsOneWidget);
    debugPrint('GH_TORCH:on');
    await checkpoint(t, 'l02_torch_on');

    await t.longPress(trigger);
    await settle(t, 1500);
    expect(find.byIcon(Icons.flashlight_on), findsNothing);
    debugPrint('GH_TORCH:off');
    await checkpoint(t, 'l03_torch_off');
  });
}
