import 'package:material_ui/material_ui.dart';

/// Стандартні відступи та радіуси — щоб усі екрани мали однаковий «ритм».
abstract final class AppSpacing {
  static const double xs = 4;
  static const double s = 8;
  static const double m = 16;
  static const double l = 24;
  static const double xl = 32;

  static const double radius = 16;
  static const double fieldRadius = 12;

  /// Максимальна ширина форм на планшетах.
  static const double formMaxWidth = 440;

  /// Максимальна ширина основного контенту на великих екранах.
  static const double contentMaxWidth = 1100;

  /// Точка, після якої макет вважається планшетним.
  static const double tabletBreakpoint = 700;

  static const gapS = SizedBox(height: s, width: s);
  static const gapM = SizedBox(height: m, width: m);
  static const gapL = SizedBox(height: l, width: l);
}
