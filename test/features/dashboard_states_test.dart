import 'package:flutter_test/flutter_test.dart';
import 'package:greenhub/app/greenhub_app.dart';
import 'package:greenhub/domain/exceptions.dart';
import 'package:greenhub/domain/models/device.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes/fake_repositories.dart';

/// Репозиторій, що перші [failures] разів відповідає помилкою сервера.
class FlakyDevices extends FakeDeviceRepository {
  FlakyDevices(this.failures);

  int failures;

  @override
  Future<List<Device>> fetchAll(String ownerEmail) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (failures-- > 0) {
      throw const ServerException(
        'Сервер тимчасово недоступний',
        statusCode: 503,
      );
    }
    return super.fetchAll(ownerEmail);
  }
}

void main() {
  testWidgets('FutureBuilder: завантаження → помилка → повтор → дані', (
    t,
  ) async {
    await setUpFakes(signedIn: demoUser, devices: FlakyDevices(1));
    await t.pumpWidget(const GreenHubApp());
    await t.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await t.pumpAndSettle();
    expect(find.text('Не вдалося завантажити дані'), findsOneWidget);
    expect(find.text('Сервер тимчасово недоступний'), findsOneWidget);

    await t.tap(find.text('Повторити'));
    await t.pumpAndSettle();
    expect(find.text('Не вдалося завантажити дані'), findsNothing);
    expect(find.text('Датчики'), findsOneWidget);
  });
}
