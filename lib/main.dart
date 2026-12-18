import 'package:greenhub/app/app_dependencies.dart';
import 'package:greenhub/app/app_routes.dart';
import 'package:greenhub/app/greenhub_app.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dependencies = await AppDependencies.create();

  // Автологін: якщо в захищеному сховищі є дійсна сесія, одразу відкриваємо
  // головний екран — навіть без Інтернету (офлайн-режим).
  final user = await dependencies.auth.currentUser();

  runApp(
    GreenHubApp(
      dependencies: dependencies,
      initialRoute: user == null ? AppRoutes.login : AppRoutes.dashboard,
    ),
  );
}
