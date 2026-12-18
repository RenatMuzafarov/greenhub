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

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({
    required this.auth,
    required this.network,
    super.key,
  });

  final IAuthRepository auth;
  final INetworkMonitor network;

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    for (final c in [_name, _email, _password, _confirm]) {
      c.dispose();
    }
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
      await widget.auth.register(
        name: _name.text,
        email: _email.text,
        password: _password.text,
      );
      if (!mounted) return;
      context.showSuccess('Акаунт створено');
      await Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.dashboard,
        (_) => false,
      );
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
        title: 'Реєстрація',
        subtitle: 'Створіть акаунт, щоб підключити свою теплицю',
        showBack: true,
        footer: LinkText(
          question: 'Вже маєте акаунт?',
          action: 'Увійти',
          onTap: () => Navigator.pop(context),
        ),
        children: [
          AppTextField(
            label: "Ім'я",
            icon: Icons.person_outline,
            controller: _name,
            validator: Validators.name,
            enabled: !_loading,
          ),
          AppSpacing.gapM,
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
            validator: Validators.password,
            enabled: !_loading,
            isPassword: true,
          ),
          AppSpacing.gapM,
          AppTextField(
            label: 'Повторіть пароль',
            icon: Icons.lock_reset,
            controller: _confirm,
            validator: Validators.confirm(() => _password.text),
            enabled: !_loading,
            isPassword: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
          ),
          AppSpacing.gapL,
          LoadingButton(
            label: 'Створити акаунт',
            loading: _loading,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
