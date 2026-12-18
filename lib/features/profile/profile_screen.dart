import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenhub/domain/models/user.dart';
import 'package:greenhub/features/profile/widgets/edit_name_dialog.dart';
import 'package:greenhub/features/profile/widgets/info_row.dart';
import 'package:greenhub/features/profile/widgets/profile_header.dart';
import 'package:greenhub/features/session/session_cubit.dart';
import 'package:greenhub/features/session/session_state.dart';
import 'package:greenhub/features/shared/theme/app_colors.dart';
import 'package:greenhub/features/shared/theme/app_spacing.dart';
import 'package:greenhub/features/shared/widgets/feedback.dart';
import 'package:greenhub/features/shared/widgets/responsive_center.dart';
import 'package:material_ui/material_ui.dart';

/// Профіль: дані та дії беруться з глобального [SessionCubit].
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _editName(BuildContext context, User user) async {
    final cubit = context.read<SessionCubit>();
    final name = await EditNameDialog.show(context, user.name);
    if (name != null && name != user.name) await cubit.rename(name);
  }

  Future<void> _logout(BuildContext context) async {
    final cubit = context.read<SessionCubit>();
    final confirmed = await context.confirm(
      title: 'Вийти з акаунта?',
      message: 'Збережену сесію буде видалено — для входу знадобиться пароль.',
      action: 'Вийти',
    );
    if (confirmed) await cubit.logout();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SessionCubit, SessionState>(
      listenWhen: (a, b) => b.notice != null && a.notice != b.notice,
      listener: (context, s) => s.notice!.isError
          ? context.showError(s.notice!.message)
          : context.showSuccess(s.notice!.message),
      builder: (context, state) => _build(context, state.user),
    );
  }

  Widget _build(BuildContext context, User? user) {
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
                    onPressed: () => _editName(context, user),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Редагувати профіль'),
                  ),
                  AppSpacing.gapM,
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.danger,
                    ),
                    onPressed: () => _logout(context),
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
