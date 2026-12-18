import 'package:material_ui/material_ui.dart';

/// Уніфіковане поле форми з іконкою (без власного стану).
///
/// Значення, текст помилки та видимість пароля зберігає кубіт форми;
/// поле лише показує їх і повідомляє про зміни через [onChanged].
class AppTextField extends StatelessWidget {
  const AppTextField({
    required this.label,
    required this.icon,
    required this.onChanged,
    this.initialValue,
    this.errorText,
    this.obscured,
    this.onToggleObscured,
    this.enabled = true,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
    super.key,
  });

  final String label;
  final IconData icon;
  final ValueChanged<String> onChanged;
  final String? initialValue;
  final String? errorText;

  /// Не `null` — це поле пароля: `true` приховує символи.
  final bool? obscured;
  final VoidCallback? onToggleObscured;
  final bool enabled;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final hidden = obscured;
    return TextFormField(
      initialValue: initialValue,
      onChanged: onChanged,
      enabled: enabled,
      obscureText: hidden ?? false,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      onFieldSubmitted: onSubmitted,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        errorText: errorText,
        errorMaxLines: 2,
        suffixIcon: hidden == null
            ? null
            : IconButton(
                tooltip: hidden ? 'Показати пароль' : 'Сховати пароль',
                icon: Icon(hidden ? Icons.visibility : Icons.visibility_off),
                onPressed: onToggleObscured,
              ),
      ),
    );
  }
}
