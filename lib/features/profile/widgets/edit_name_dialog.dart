import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenhub/features/profile/cubit/name_form_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Діалог зміни імені (стан поля — [NameFormCubit]).
class EditNameDialog extends StatelessWidget {
  const EditNameDialog({required this.initial, super.key});

  final String initial;

  static Future<String?> show(BuildContext context, String initial) {
    return showDialog<String>(
      context: context,
      builder: (_) => EditNameDialog(initial: initial),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => NameFormCubit(initial),
      child: BlocConsumer<NameFormCubit, NameFormState>(
        listenWhen: (_, b) => b.result != null,
        listener: (context, s) => Navigator.pop(context, s.result),
        builder: (context, state) {
          final cubit = context.read<NameFormCubit>();
          return AlertDialog(
            title: const Text('Зміна імені'),
            content: TextFormField(
              initialValue: initial,
              autofocus: true,
              onChanged: cubit.changed,
              onFieldSubmitted: (_) => cubit.submit(),
              decoration: InputDecoration(
                labelText: "Ім'я",
                errorText: state.error,
                errorMaxLines: 2,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Скасувати'),
              ),
              TextButton(
                onPressed: cubit.submit,
                child: const Text('Зберегти'),
              ),
            ],
          );
        },
      ),
    );
  }
}
