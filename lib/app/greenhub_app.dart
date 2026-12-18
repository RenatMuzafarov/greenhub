import 'package:greenhub/app/app_dependencies.dart';
import 'package:greenhub/app/app_routes.dart';
import 'package:greenhub/features/shared/theme/app_theme.dart';
import 'package:greenhub/features/shared/widgets/network_banner.dart';
import 'package:material_ui/material_ui.dart';

class GreenHubApp extends StatelessWidget {
  const GreenHubApp({
    required this.dependencies,
    this.initialRoute = AppRoutes.login,
    super.key,
  });

  final AppDependencies dependencies;

  /// Стартовий маршрут: `dashboard`, якщо збережена сесія ще дійсна.
  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    final routes = AppRoutes.table(dependencies);
    return MaterialApp(
      title: 'GreenHub',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: initialRoute,
      routes: routes,
      // Лише один стартовий екран у стеку: без «Назад» на головному
      // після автологіну (стандартно Flutter кладе під нього ще й '/').
      onGenerateInitialRoutes: (name) => [
        MaterialPageRoute<void>(
          builder: routes[name] ?? routes[AppRoutes.login]!,
          settings: RouteSettings(name: name),
        ),
      ],
      builder: (context, child) => NetworkBanner(
        monitor: dependencies.network,
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
