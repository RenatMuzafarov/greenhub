import 'package:greenhub/domain/models/device.dart';
import 'package:greenhub/domain/validators.dart';
import 'package:greenhub/features/shared/theme/app_spacing.dart';
import 'package:greenhub/features/shared/ui_mappers.dart';
import 'package:greenhub/features/shared/widgets/app_text_field.dart';
import 'package:material_ui/material_ui.dart';

/// Дані, введені у форму пристрою.
typedef DeviceDraft = ({String name, DeviceType type, String zone});

/// Нижня панель створення/редагування пристрою.
class DeviceFormSheet extends StatefulWidget {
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
  State<DeviceFormSheet> createState() => _DeviceFormSheetState();
}

class _DeviceFormSheetState extends State<DeviceFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _zone = TextEditingController(text: widget.initial?.zone);
  late DeviceType _type = widget.initial?.type ?? DeviceType.fan;

  @override
  void dispose() {
    _name.dispose();
    _zone.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop<DeviceDraft>(context, (
      name: _name.text.trim(),
      type: _type,
      zone: _zone.text.trim(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.initial != null;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.l,
        0,
        AppSpacing.l,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.l,
      ),
      child: Form(
        key: _formKey,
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
              controller: _name,
              validator: (v) => Validators.required(v, field: 'Назва'),
            ),
            AppSpacing.gapM,
            DropdownButtonFormField<DeviceType>(
              initialValue: _type,
              decoration: const InputDecoration(
                labelText: 'Тип',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: [
                for (final t in DeviceType.values)
                  DropdownMenuItem(value: t, child: Text(t.label)),
              ],
              onChanged: (t) => setState(() => _type = t ?? _type),
            ),
            AppSpacing.gapM,
            AppTextField(
              label: 'Зона теплиці',
              icon: Icons.place_outlined,
              controller: _zone,
              validator: (v) => Validators.required(v, field: 'Зона'),
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
            ),
            AppSpacing.gapL,
            FilledButton(
              onPressed: _save,
              child: Text(isEdit ? 'Зберегти' : 'Додати'),
            ),
          ],
        ),
      ),
    );
  }
}
