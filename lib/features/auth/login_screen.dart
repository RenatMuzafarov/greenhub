import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenhub/app/app_routes.dart';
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

/// Екран входу. Весь стан — у [LoginCubit]; навігацію після успіху
/// виконує корінь застосунку за станом сесії.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthFormCubit>(
      create: (_) => getIt<LoginCubit>(),
      child: BlocConsumer<AuthFormCubit, AuthFormState>(
        listenWhen: (a, b) => b.failure != null && a.failure != b.failure,
        listener: (context, s) => context.showError(s.failure!.message),
        builder: (context, state) {
          final cubit = context.read<AuthFormCubit>();
          return AuthScaffold(
            title: 'Вхід',
            subtitle: 'Керуйте своєю теплицею з будь-якого місця',
            footer: LinkText(
              question: 'Немає акаунта?',
              action: 'Зареєструватися',
              onTap: () => Navigator.pushNamed(context, AppRoutes.register),
            ),
            children: [
              EmailField(state: state, cubit: cubit),
              AppSpacing.gapM,
              PasswordField(state: state, cubit: cubit, last: true),
              AppSpacing.gapL,
              LoadingButton(
                label: 'Увійти',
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
