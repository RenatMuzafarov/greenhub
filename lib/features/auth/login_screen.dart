import 'package:greenhub/app/app_routes.dart';
import 'package:greenhub/domain/exceptions.dart';
import 'package:greenhub/domain/repositories/auth_repository.dart';
import 'package:greenhub/domain/services/network_monitor.dart';
import 'package:greenhub/domain/validators.dart';
import 'package:greenhub/features/shared/theme/app_spacing.dart';
import 'package:greenhub/features/shared/widgets/app_text_field.dart';
import 'package:greenhub/features/shared/widgets/auth_scaffold.dart';
import 'package:greenhub/features/shared/widgets/feedback.dart';
import 'package:greenhub/features/shared/widgets/link_text.dart';
import 'package:greenhub/features/shared/widgets/loading_button.dart';
import 'package:material_ui/material_ui.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({required this.auth, required this.network, super.key});

  final IAuthRepository auth;
  final INetworkMonitor network;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      if (!await widget.network.isOnline()) {
        if (mounted) context.showError(offlineMessage);
        return;
      }
      await widget.auth.login(email: _email.text, password: _password.text);
      if (!mounted) return;
      await Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
    } on AuthException catch (e) {
      if (mounted) context.showError(e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: AuthScaffold(
        title: 'Вхід',
        subtitle: 'Керуйте своєю теплицею з будь-якого місця',
        footer: LinkText(
          question: 'Немає акаунта?',
          action: 'Зареєструватися',
          onTap: () => Navigator.pushNamed(context, AppRoutes.register),
        ),
        children: [
          AppTextField(
            label: 'Email',
            icon: Icons.alternate_email,
            controller: _email,
            validator: Validators.email,
            enabled: !_loading,
            keyboardType: TextInputType.emailAddress,
          ),
          AppSpacing.gapM,
          AppTextField(
            label: 'Пароль',
            icon: Icons.lock_outline,
            controller: _password,
            validator: (v) => (v ?? '').isEmpty ? 'Введіть пароль' : null,
            enabled: !_loading,
            isPassword: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
          ),
          AppSpacing.gapL,
          LoadingButton(label: 'Увійти', loading: _loading, onPressed: _submit),
        ],
      ),
    );
  }
}
