import 'package:greenhub/app/app_routes.dart';
import 'package:greenhub/theme/app_spacing.dart';
import 'package:greenhub/widgets/app_text_field.dart';
import 'package:greenhub/widgets/auth_scaffold.dart';
import 'package:greenhub/widgets/link_text.dart';
import 'package:material_ui/material_ui.dart';

class RegistrationScreen extends StatelessWidget {
  const RegistrationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Реєстрація',
      subtitle: 'Створіть акаунт, щоб підключити свою теплицю',
      showBack: true,
      footer: LinkText(
        question: 'Вже маєте акаунт?',
        action: 'Увійти',
        onTap: () => Navigator.pop(context),
      ),
      children: [
        const AppTextField(label: "Ім'я", icon: Icons.person_outline),
        AppSpacing.gapM,
        const AppTextField(
          label: 'Email',
          icon: Icons.alternate_email,
          keyboardType: TextInputType.emailAddress,
        ),
        AppSpacing.gapM,
        const AppTextField(
          label: 'Пароль',
          icon: Icons.lock_outline,
          isPassword: true,
        ),
        AppSpacing.gapM,
        const AppTextField(
          label: 'Повторіть пароль',
          icon: Icons.lock_reset,
          isPassword: true,
          textInputAction: TextInputAction.done,
        ),
        AppSpacing.gapL,
        FilledButton(
          onPressed: () => Navigator.pushNamedAndRemoveUntil(
            context,
            AppRoutes.dashboard,
            (_) => false,
          ),
          child: const Text('Створити акаунт'),
        ),
      ],
    );
  }
}
