import 'package:greenhub/app/app_dependencies.dart';
import 'package:greenhub/features/auth/login_screen.dart';
import 'package:greenhub/features/auth/registration_screen.dart';
import 'package:greenhub/features/dashboard/dashboard_screen.dart';
import 'package:greenhub/features/profile/profile_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Іменовані маршрути застосунку (Navigator 1.0).
///
/// Залежності передаються екранам через конструктор — жоден віджет не
/// створює репозиторії самостійно.
abstract final class AppRoutes {
  static const login = '/';
  static const register = '/register';
  static const dashboard = '/dashboard';
  static const profile = '/profile';

  static Map<String, WidgetBuilder> table(AppDependencies deps) => {
    login: (_) => LoginScreen(auth: deps.auth),
    register: (_) => RegistrationScreen(auth: deps.auth),
    dashboard: (_) => DashboardScreen(
      auth: deps.auth,
      devices: deps.devices,
      sensors: deps.sensors,
    ),
    profile: (_) => ProfileScreen(auth: deps.auth),
  };
}
