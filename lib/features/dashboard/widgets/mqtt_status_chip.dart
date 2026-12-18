import 'package:greenhub/domain/repositories/sensor_repository.dart';
import 'package:greenhub/features/shared/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Індикатор стану підключення до MQTT-брокера.
class MqttStatusChip extends StatelessWidget {
  const MqttStatusChip({required this.state, super.key});

  final SensorConnection state;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (state) {
      SensorConnection.connected => ('MQTT онлайн', AppColors.primary),
      SensorConnection.connecting => ('Підключення…', AppColors.light),
      SensorConnection.disconnected => ('MQTT офлайн', AppColors.danger),
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.circle, size: 10, color: color),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}
