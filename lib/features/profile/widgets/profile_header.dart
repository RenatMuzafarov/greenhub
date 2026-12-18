import 'package:greenhub/models/user_profile.dart';
import 'package:greenhub/theme/app_colors.dart';
import 'package:greenhub/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Аватар з ініціалами, ім'я та email користувача.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({required this.user, super.key});

  final UserProfile user;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        CircleAvatar(
          radius: 44,
          backgroundColor: AppColors.primary,
          child: Text(
            user.initials,
            style: text.headlineMedium?.copyWith(color: Colors.white),
          ),
        ),
        AppSpacing.gapM,
        Text(
          user.name,
          textAlign: TextAlign.center,
          style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          user.email,
          style: text.bodyLarge?.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
