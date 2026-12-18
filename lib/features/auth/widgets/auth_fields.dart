import 'package:greenhub/features/auth/cubit/auth_form_cubit.dart';
import 'package:greenhub/features/auth/cubit/auth_form_state.dart';
import 'package:greenhub/features/shared/widgets/app_text_field.dart';
import 'package:material_ui/material_ui.dart';

/// Поля форм входу й реєстрації, прив'язані до [AuthFormCubit].
class NameField extends StatelessWidget {
  const NameField({required this.state, required this.cubit, super.key});

  final AuthFormState state;
  final AuthFormCubit cubit;

  @override
  Widget build(BuildContext context) => AppTextField(
    label: "Ім'я",
    icon: Icons.person_outline,
    onChanged: cubit.nameChanged,
    errorText: state.nameError,
    enabled: !state.submitting,
  );
}

class EmailField extends StatelessWidget {
  const EmailField({required this.state, required this.cubit, super.key});

  final AuthFormState state;
  final AuthFormCubit cubit;

  @override
  Widget build(BuildContext context) => AppTextField(
    label: 'Email',
    icon: Icons.alternate_email,
    onChanged: cubit.emailChanged,
    errorText: state.emailError,
    enabled: !state.submitting,
    keyboardType: TextInputType.emailAddress,
  );
}

class PasswordField extends StatelessWidget {
  const PasswordField({
    required this.state,
    required this.cubit,
    this.confirm = false,
    this.last = false,
    super.key,
  });

  final AuthFormState state;
  final AuthFormCubit cubit;

  /// Поле «Повторіть пароль».
  final bool confirm;

  /// Останнє поле форми: Enter відправляє форму.
  final bool last;

  @override
  Widget build(BuildContext context) => AppTextField(
    label: confirm ? 'Повторіть пароль' : 'Пароль',
    icon: confirm ? Icons.lock_reset : Icons.lock_outline,
    onChanged: confirm ? cubit.confirmChanged : cubit.passwordChanged,
    errorText: confirm ? state.confirmError : state.passwordError,
    enabled: !state.submitting,
    obscured: !state.passwordVisible,
    onToggleObscured: cubit.togglePasswordVisibility,
    textInputAction: last ? TextInputAction.done : TextInputAction.next,
    onSubmitted: last ? (_) => cubit.submit() : null,
  );
}
