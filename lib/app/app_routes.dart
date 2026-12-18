import 'package:greenhub/features/auth/login_screen.dart';
import 'package:greenhub/features/auth/registration_screen.dart';
import 'package:greenhub/features/dashboard/dashboard_screen.dart';
import 'package:greenhub/features/profile/profile_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Іменовані маршрути застосунку (Navigator 1.0).
///
/// Екрани не приймають репозиторії: свої кубіти вони беруть з get_it
/// через `BlocProvider`.
abstract final class AppRoutes {
  static const login = '/';
  static const register = '/register';
  static const dashboard = '/dashboard';
  static const profile = '/profile';

  static Map<String, WidgetBuilder> table() => {
    login: (_) => const LoginScreen(),
    register: (_) => const RegistrationScreen(),
    dashboard: (_) => const DashboardScreen(),
    profile: (_) => const ProfileScreen(),
  };
}
