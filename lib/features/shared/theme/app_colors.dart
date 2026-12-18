import 'package:material_ui/material_ui.dart';

/// Єдина кольорова палітра застосунку.
abstract final class AppColors {
  static const primary = Color(0xFF2E7D32);
  static const secondary = Color(0xFF00897B);
  static const background = Color(0xFFF4F8F3);
  static const surface = Colors.white;
  static const textPrimary = Color(0xFF1B2A1E);
  static const textSecondary = Color(0xFF5F6F62);
  static const border = Color(0xFFD5E0D6);
  static const danger = Color(0xFFC62828);

  // Кольори для типів датчиків.
  static const temperature = Color(0xFFEF6C00);
  static const humidity = Color(0xFF1E88E5);
  static const soil = Color(0xFF6D4C41);
  static const light = Color(0xFFF9A825);
}
