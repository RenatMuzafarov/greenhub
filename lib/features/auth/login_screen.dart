import 'package:greenhub/app/app_routes.dart';
import 'package:greenhub/theme/app_spacing.dart';
import 'package:greenhub/widgets/app_text_field.dart';
import 'package:greenhub/widgets/auth_scaffold.dart';
import 'package:greenhub/widgets/link_text.dart';
import 'package:material_ui/material_ui.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Вхід',
      subtitle: 'Керуйте своєю теплицею з будь-якого місця',
      footer: LinkText(
        question: 'Немає акаунта?',
        action: 'Зареєструватися',
        onTap: () => Navigator.pushNamed(context, AppRoutes.register),
      ),
      children: [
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
          textInputAction: TextInputAction.done,
        ),
        AppSpacing.gapL,
        FilledButton(
          onPressed: () =>
              Navigator.pushReplacementNamed(context, AppRoutes.dashboard),
          child: const Text('Увійти'),
        ),
      ],
    );
  }
}
