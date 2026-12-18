import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenhub/app/app_bloc_observer.dart';
import 'package:greenhub/app/di.dart';
import 'package:greenhub/app/greenhub_app.dart';
import 'package:greenhub/features/session/session_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

/// Пауза в реальному часі: дає час анімаціям і зовнішньому записувачу
/// екрана зафіксувати стан.
Future<void> settle(WidgetTester t, [int ms = 600]) async {
  await t.pumpAndSettle();
  await Future<void>.delayed(Duration(milliseconds: ms));
  await t.pump();
}

/// Контрольна точка сценарію: маркер у лог + пауза для скріншота.
Future<void> checkpoint(WidgetTester t, String name) async {
  await settle(t, 300);
  debugPrint('GH_SHOT:$name');
  await Future<void>.delayed(const Duration(milliseconds: 1500));
}

/// Сигнал зовнішньому записувачу почати відео (після запуску застосунку).
Future<void> startRecording() async {
  debugPrint('GH_REC_START');
  await Future<void>.delayed(const Duration(milliseconds: 2000));
}

Future<void> enter(WidgetTester t, String label, String text) async {
  final field = find.widgetWithText(TextFormField, label).last;
  await t.ensureVisible(field);
  await t.enterText(field, text);
  await settle(t, 250);
}

Future<void> tapText(WidgetTester t, String text, {int ms = 500}) async {
  final target = find.text(text).last;
  await t.ensureVisible(target);
  await t.tap(target);
  await settle(t, ms);
}

Future<void> hideKeyboard(WidgetTester t) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await settle(t, 200);
}

/// Чисте сховище перед сценарієм.
Future<void> resetStorage() async {
  await SharedPreferencesAsync().clear();
  await const FlutterSecureStorage().deleteAll();
  await deleteDatabase(p.join(await getDatabasesPath(), 'greenhub.db'));
}

/// Запуск застосунку так само, як у `main()`: get_it + відновлення сесії.
Future<void> launchApp(WidgetTester t) async {
  Bloc.observer = const AppBlocObserver();
  await configureDependencies();
  await getIt<SessionCubit>().restore();
  await t.pumpWidget(const GreenHubApp());
}
