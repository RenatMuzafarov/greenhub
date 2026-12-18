import 'package:greenhub/screens/dashboard_screen.dart';
import 'package:greenhub/screens/login_screen.dart';
import 'package:greenhub/screens/profile_screen.dart';
import 'package:greenhub/screens/registration_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Іменовані маршрути застосунку (Navigator 1.0).
abstract final class AppRoutes {
  static const login = '/';
  static const register = '/register';
  static const dashboard = '/dashboard';
  static const profile = '/profile';

  static final Map<String, WidgetBuilder> table = {
    login: (_) => const LoginScreen(),
    register: (_) => const RegistrationScreen(),
    dashboard: (_) => const DashboardScreen(),
    profile: (_) => const ProfileScreen(),
  };

  /// Невідомий маршрут → повертаємо користувача на екран входу.
  static Route<void> unknown(RouteSettings settings) => MaterialPageRoute(
    builder: (_) => const LoginScreen(),
    settings: settings,
  );
}
