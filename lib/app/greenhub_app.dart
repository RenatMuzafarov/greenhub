import 'package:greenhub/app/app_routes.dart';
import 'package:greenhub/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

class GreenHubApp extends StatelessWidget {
  const GreenHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GreenHub',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: AppRoutes.login,
      routes: AppRoutes.table,
      onUnknownRoute: AppRoutes.unknown,
    );
  }
}
