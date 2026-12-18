import 'package:greenhub/features/shared/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Попередження при запуску без мережі (офлайн-автологін).
abstract final class OfflineDialog {
  static Future<void> show(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.wifi_off, color: AppColors.danger, size: 40),
        title: const Text('Офлайн-режим'),
        content: const Text(
          'Немає зʼєднання з Інтернетом. Ви увійшли за збереженою сесією, '
          'але показники датчиків не оновлюються, доки мережа не з’явиться.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Зрозуміло'),
          ),
        ],
      ),
    );
  }
}
