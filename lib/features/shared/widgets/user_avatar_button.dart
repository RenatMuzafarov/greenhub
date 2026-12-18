import 'package:greenhub/features/shared/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Кругла кнопка з ініціалами користувача в AppBar.
class UserAvatarButton extends StatelessWidget {
  const UserAvatarButton({
    required this.initials,
    required this.onPressed,
    super.key,
  });

  final String initials;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Профіль',
      onPressed: onPressed,
      icon: CircleAvatar(
        backgroundColor: AppColors.primary,
        child: Text(initials, style: const TextStyle(color: Colors.white)),
      ),
    );
  }
}
