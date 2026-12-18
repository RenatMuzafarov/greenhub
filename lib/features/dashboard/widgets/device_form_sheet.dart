import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenhub/domain/models/device.dart';
import 'package:greenhub/features/dashboard/cubit/device_form_cubit.dart';
import 'package:greenhub/features/shared/theme/app_spacing.dart';
import 'package:greenhub/features/shared/ui_mappers.dart';
import 'package:greenhub/features/shared/widgets/app_text_field.dart';
import 'package:material_ui/material_ui.dart';

/// Нижня панель створення/редагування пристрою (стан — [DeviceFormCubit]).
class DeviceFormSheet extends StatelessWidget {
  const DeviceFormSheet({this.initial, super.key});

  final Device? initial;

  /// Показує форму; повертає введені дані або `null`, якщо скасовано.
  static Future<DeviceDraft?> show(BuildContext context, {Device? initial}) {
    return showModalBottomSheet<DeviceDraft>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => DeviceFormSheet(initial: initial),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = initial != null;
    return BlocProvider(
      create: (_) => DeviceFormCubit(initial),
      child: BlocConsumer<DeviceFormCubit, DeviceFormState>(
        listenWhen: (_, b) => b.result != null,
        listener: (context, s) => Navigator.pop(context, s.result),
        builder: (context, state) {
          final cubit = context.read<DeviceFormCubit>();
          return Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.l,
              0,
              AppSpacing.l,
              MediaQuery.viewInsetsOf(context).bottom + AppSpacing.l,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  isEdit ? 'Редагування пристрою' : 'Новий пристрій',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                AppSpacing.gapM,
                AppTextField(
                  label: 'Назва',
                  icon: Icons.label_outline,
                  initialValue: initial?.name,
                  onChanged: cubit.nameChanged,
                  errorText: state.nameError,
                ),
                AppSpacing.gapM,
                DropdownButtonFormField<DeviceType>(
                  initialValue: state.type,
                  decoration: const InputDecoration(
                    labelText: 'Тип',
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  items: [
                    for (final t in DeviceType.values)
                      DropdownMenuItem(value: t, child: Text(t.label)),
                  ],
                  onChanged: cubit.typeChanged,
                ),
                AppSpacing.gapM,
                AppTextField(
                  label: 'Зона теплиці',
                  icon: Icons.place_outlined,
                  initialValue: initial?.zone,
                  onChanged: cubit.zoneChanged,
                  errorText: state.zoneError,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => cubit.submit(),
                ),
                AppSpacing.gapL,
                FilledButton(
                  onPressed: cubit.submit,
                  child: Text(isEdit ? 'Зберегти' : 'Додати'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
