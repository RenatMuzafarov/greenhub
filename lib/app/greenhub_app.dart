import 'package:greenhub/app/app_dependencies.dart';
import 'package:greenhub/app/app_routes.dart';
import 'package:greenhub/features/shared/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

class GreenHubApp extends StatelessWidget {
  const GreenHubApp({required this.dependencies, super.key});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GreenHub',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: AppRoutes.login,
      routes: AppRoutes.table(dependencies),
    );
  }
}
