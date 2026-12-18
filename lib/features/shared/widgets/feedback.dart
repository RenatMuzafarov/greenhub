import 'package:greenhub/features/shared/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Текст помилки, коли дія вимагає Інтернету.
const offlineMessage = "Немає з'єднання з Інтернетом. Перевірте мережу";

/// Єдиний стиль повідомлень і підтверджень для всього застосунку.
extension FeedbackX on BuildContext {
  void showError(String message) => _snack(message, AppColors.danger);

  void showSuccess(String message) => _snack(message, AppColors.primary);

  void _snack(String message, Color color) {
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: color,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  /// Діалог «Так/Ні». Повертає `true`, якщо користувач підтвердив дію.
  Future<bool> confirm({
    required String title,
    required String message,
    String action = 'Так',
  }) async {
    final result = await showDialog<bool>(
      context: this,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Скасувати'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              minimumSize: const Size(88, 44),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}
