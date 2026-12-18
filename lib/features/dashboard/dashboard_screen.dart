import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenhub/app/app_routes.dart';
import 'package:greenhub/app/di.dart';
import 'package:greenhub/features/dashboard/cubit/devices_cubit.dart';
import 'package:greenhub/features/dashboard/cubit/devices_state.dart';
import 'package:greenhub/features/dashboard/cubit/flashlight_cubit.dart';
import 'package:greenhub/features/dashboard/cubit/sensors_cubit.dart';
import 'package:greenhub/features/dashboard/widgets/dashboard_view.dart';
import 'package:greenhub/features/dashboard/widgets/device_form_sheet.dart';
import 'package:greenhub/features/dashboard/widgets/live_sensors_section.dart';
import 'package:greenhub/features/dashboard/widgets/offline_dialog.dart';
import 'package:greenhub/features/session/session_cubit.dart';
import 'package:greenhub/features/shared/widgets/error_state.dart';
import 'package:greenhub/features/shared/widgets/feedback.dart';
import 'package:greenhub/features/shared/widgets/user_avatar_button.dart';
import 'package:material_ui/material_ui.dart';

/// Головний екран. Стан — у [DevicesCubit] і [SensorsCubit]; віджет
/// лише малює його через `BlocBuilder` (замість FutureBuilder).
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<DevicesCubit>()..load()),
        BlocProvider(create: (_) => getIt<SensorsCubit>()),
        BlocProvider(create: (_) => getIt<FlashlightCubit>()),
      ],
      child: const BlocListener<DevicesCubit, DevicesState>(
        listener: _onDevicesChanged,
        child: _DashboardScaffold(),
      ),
    );
  }

  static void _onDevicesChanged(BuildContext context, DevicesState state) {
    final notice = state.notice;
    if (notice != null) {
      notice.isError
          ? context.showError(notice.message)
          : context.showSuccess(notice.message);
    }
  }
}

class _DashboardScaffold extends StatelessWidget {
  const _DashboardScaffold();

  @override
  Widget build(BuildContext context) {
    final user = context.select((SessionCubit c) => c.state.user);
    final cubit = context.read<DevicesCubit>();
    return BlocConsumer<DevicesCubit, DevicesState>(
      // Офлайн-попередження — один раз, коли дані вперше прийшли з кешу.
      listenWhen: (a, b) => b.offline && !a.offline,
      listener: (context, _) => OfflineDialog.show(context),
      builder: (context, state) => Scaffold(
        appBar: AppBar(
          title: Text(user == null ? 'GreenHub' : 'Привіт, ${user.firstName}!'),
          actions: [
            if (user != null)
              UserAvatarButton(
                initials: user.initials,
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.profile),
              ),
          ],
        ),
        floatingActionButton: state.status == DevicesStatus.success
            ? FloatingActionButton.extended(
                onPressed: () async {
                  final draft = await DeviceFormSheet.show(context);
                  if (draft != null) await cubit.add(draft);
                },
                icon: const Icon(Icons.add),
                label: const Text('Пристрій'),
              )
            : null,
        body: switch (state.status) {
          DevicesStatus.loading when state.devices.isEmpty => const Center(
            child: CircularProgressIndicator(),
          ),
          DevicesStatus.failure => ErrorState(
            message: state.error ?? 'Невідома помилка',
            onRetry: cubit.load,
          ),
          _ => DashboardView(
            sensorsSection: const LiveSensorsSection(),
            devices: state.devices,
            onRefresh: cubit.load,
            onToggle: cubit.toggle,
            onEdit: (device) async {
              final draft = await DeviceFormSheet.show(
                context,
                initial: device,
              );
              if (draft != null) await cubit.edit(device, draft);
            },
            onDelete: (device) async {
              final ok = await context.confirm(
                title: 'Видалити пристрій?',
                message:
                    '«${device.name}» буде видалено без '
                    'можливості відновлення.',
                action: 'Видалити',
              );
              if (ok) await cubit.delete(device);
            },
          ),
        },
      ),
    );
  }
}
