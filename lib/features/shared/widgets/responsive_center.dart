import 'package:greenhub/features/shared/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Обмежує ширину контенту та додає прокрутку.
///
/// На телефоні контент займає всю ширину, на планшеті — центрується і
/// не розтягується більше ніж на [maxWidth]. Прокрутка гарантує відсутність
/// вертикальних overflow навіть на iPhone 8 із відкритою клавіатурою.
class ResponsiveCenter extends StatelessWidget {
  const ResponsiveCenter({
    required this.child,
    this.maxWidth = AppSpacing.contentMaxWidth,
    this.padding = const EdgeInsets.all(AppSpacing.m),
    super.key,
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: padding,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      ),
    );
  }
}
