import 'package:greenhub/app/app_routes.dart';
import 'package:greenhub/domain/exceptions.dart';
import 'package:greenhub/domain/models/user.dart';
import 'package:greenhub/domain/repositories/auth_repository.dart';
import 'package:greenhub/features/profile/widgets/edit_name_dialog.dart';
import 'package:greenhub/features/profile/widgets/info_row.dart';
import 'package:greenhub/features/profile/widgets/profile_header.dart';
import 'package:greenhub/features/shared/theme/app_colors.dart';
import 'package:greenhub/features/shared/theme/app_spacing.dart';
import 'package:greenhub/features/shared/widgets/feedback.dart';
import 'package:greenhub/features/shared/widgets/responsive_center.dart';
import 'package:material_ui/material_ui.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({required this.auth, super.key});

  final IAuthRepository auth;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  User? _user;

  @override
  void initState() {
    super.initState();
    widget.auth.currentUser().then((u) {
      if (mounted) setState(() => _user = u);
    });
  }

  Future<void> _editName(User user) async {
    final name = await EditNameDialog.show(context, user.name);
    if (name == null || name == user.name) return;
    try {
      final saved = await widget.auth.updateProfile(user.copyWith(name: name));
      if (!mounted) return;
      setState(() => _user = saved);
      context.showSuccess("Ім'я оновлено");
    } on AppException catch (e) {
      if (mounted) context.showError(e.message);
    }
  }

  Future<void> _logout() async {
    final confirmed = await context.confirm(
      title: 'Вийти з акаунта?',
      message: 'Збережену сесію буде видалено — для входу знадобиться пароль.',
      action: 'Вийти',
    );
    if (!confirmed) return;
    await widget.auth.logout();
    if (!mounted) return;
    await Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.login,
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;
    return Scaffold(
      appBar: AppBar(title: const Text('Профіль')),
      body: user == null
          ? const Center(child: CircularProgressIndicator())
          : ResponsiveCenter(
              maxWidth: AppSpacing.formMaxWidth + 160,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ProfileHeader(user: user),
                  AppSpacing.gapL,
                  Card(
                    child: Column(
                      children: [
                        InfoRow(
                          icon: Icons.person_outline,
                          label: "Ім'я",
                          value: user.name,
                        ),
                        InfoRow(
                          icon: Icons.alternate_email,
                          label: 'Email',
                          value: user.email,
                        ),
                        InfoRow(
                          icon: Icons.event_available,
                          label: 'Зареєстровано',
                          value: _formatDate(user.createdAt),
                        ),
                      ],
                    ),
                  ),
                  AppSpacing.gapL,
                  OutlinedButton.icon(
                    onPressed: () => _editName(user),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Редагувати профіль'),
                  ),
                  AppSpacing.gapM,
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.danger,
                    ),
                    onPressed: _logout,
                    icon: const Icon(Icons.logout),
                    label: const Text('Вийти'),
                  ),
                ],
              ),
            ),
    );
  }

  static String _formatDate(DateTime d) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(d.day)}.${two(d.month)}.${d.year}';
  }
}
