import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenhub/app/di.dart';
import 'package:greenhub/features/auth/cubit/auth_form_cubit.dart';
import 'package:greenhub/features/auth/cubit/auth_form_state.dart';
import 'package:greenhub/features/auth/widgets/auth_fields.dart';
import 'package:greenhub/features/shared/theme/app_spacing.dart';
import 'package:greenhub/features/shared/widgets/auth_scaffold.dart';
import 'package:greenhub/features/shared/widgets/feedback.dart';
import 'package:greenhub/features/shared/widgets/link_text.dart';
import 'package:greenhub/features/shared/widgets/loading_button.dart';
import 'package:material_ui/material_ui.dart';

/// Екран реєстрації: валідація — у стані кубіта, а не у віджеті.
class RegistrationScreen extends StatelessWidget {
  const RegistrationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthFormCubit>(
      create: (_) => getIt<RegistrationCubit>(),
      child: BlocConsumer<AuthFormCubit, AuthFormState>(
        listenWhen: (a, b) => b.failure != null && a.failure != b.failure,
        listener: (context, s) => context.showError(s.failure!.message),
        builder: (context, state) {
          final cubit = context.read<AuthFormCubit>();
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
              NameField(state: state, cubit: cubit),
              AppSpacing.gapM,
              EmailField(state: state, cubit: cubit),
              AppSpacing.gapM,
              PasswordField(state: state, cubit: cubit),
              AppSpacing.gapM,
              PasswordField(
                state: state,
                cubit: cubit,
                confirm: true,
                last: true,
              ),
              AppSpacing.gapL,
              LoadingButton(
                label: 'Створити акаунт',
                loading: state.submitting,
                onPressed: cubit.submit,
              ),
            ],
          );
        },
      ),
    );
  }
}
