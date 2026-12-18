import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenhub/features/dashboard/cubit/flashlight_cubit.dart';
import 'package:greenhub/features/shared/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Пасхалка: довге натискання на листок у картці теплиці вмикає
/// ліхтарик телефона (нічний огляд рослин). Підказок в інтерфейсі немає.
class FlashlightEasterEgg extends StatelessWidget {
  const FlashlightEasterEgg({super.key});

  static const triggerKey = Key('flashlight-easter-egg');

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FlashlightCubit, FlashlightState>(
      listenWhen: (a, b) => b.unavailable != null && a != b,
      listener: (context, s) =>
          _showUnavailable(context, s.unavailable!.message),
      builder: (context, state) => GestureDetector(
        key: triggerKey,
        onLongPress: () {
          HapticFeedback.mediumImpact();
          context.read<FlashlightCubit>().toggle();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: state.isOn
                ? const [BoxShadow(color: Colors.amber, blurRadius: 28)]
                : const [],
          ),
          child: Icon(
            state.isOn ? Icons.flashlight_on : Icons.eco,
            color: state.isOn ? Colors.amber.shade200 : Colors.white,
            size: 56,
          ),
        ),
      ),
    );
  }

  static Future<void> _showUnavailable(BuildContext context, String message) {
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.no_flash, color: AppColors.danger, size: 40),
        title: const Text('Ліхтарик недоступний'),
        content: Text(message),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Зрозуміло'),
          ),
        ],
      ),
    );
  }
}
