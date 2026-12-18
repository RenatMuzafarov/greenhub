import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenhub/domain/models/sensor_reading.dart';
import 'package:greenhub/features/dashboard/cubit/sensors_cubit.dart';
import 'package:greenhub/features/dashboard/widgets/mqtt_status_chip.dart';
import 'package:greenhub/features/dashboard/widgets/sensor_card.dart';
import 'package:greenhub/features/shared/widgets/adaptive_grid.dart';
import 'package:greenhub/features/shared/widgets/section_header.dart';
import 'package:material_ui/material_ui.dart';

/// Секція датчиків: перемальовується при кожному новому MQTT-повідомленні.
class LiveSensorsSection extends StatelessWidget {
  const LiveSensorsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SensorsCubit, SensorsState>(
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Датчики',
            trailingWidget: MqttStatusChip(state: state.connection),
          ),
          AdaptiveGrid(
            children: [
              for (final kind in SensorKind.values)
                SensorCard(kind: kind, reading: state.readings[kind]),
            ],
          ),
        ],
      ),
    );
  }
}
