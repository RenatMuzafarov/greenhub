import 'dart:async';

import 'package:greenhub/domain/models/sensor_reading.dart';
import 'package:greenhub/domain/repositories/sensor_repository.dart';
import 'package:greenhub/features/dashboard/widgets/mqtt_status_chip.dart';
import 'package:greenhub/features/dashboard/widgets/sensor_card.dart';
import 'package:greenhub/features/shared/widgets/adaptive_grid.dart';
import 'package:greenhub/features/shared/widgets/section_header.dart';
import 'package:material_ui/material_ui.dart';

/// Секція датчиків, що оновлюється в реальному часі з MQTT.
///
/// Обидві підписки (`watch`, `connection`) скасовуються в [dispose], тож
/// після виходу з екрана не залишається «висячих» слухачів.
class LiveSensorsSection extends StatefulWidget {
  const LiveSensorsSection({required this.repository, super.key});

  final ISensorRepository repository;

  @override
  State<LiveSensorsSection> createState() => _LiveSensorsSectionState();
}

class _LiveSensorsSectionState extends State<LiveSensorsSection> {
  late final Map<SensorKind, SensorReading> _latest = {
    ...widget.repository.latest,
  };
  late SensorConnection _connection = widget.repository.currentConnection;
  StreamSubscription<SensorReading>? _readingsSub;
  StreamSubscription<SensorConnection>? _connectionSub;

  @override
  void initState() {
    super.initState();
    final repo = widget.repository;
    _readingsSub = repo.watch().listen(
      (r) => setState(() => _latest[r.kind] = r),
    );
    _connectionSub = repo.connection.listen(
      (c) => setState(() => _connection = c),
    );
    repo.connect();
  }

  @override
  void dispose() {
    _readingsSub?.cancel();
    _connectionSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Датчики',
          trailingWidget: MqttStatusChip(state: _connection),
        ),
        AdaptiveGrid(
          children: [
            for (final kind in SensorKind.values)
              SensorCard(kind: kind, reading: _latest[kind]),
          ],
        ),
      ],
    );
  }
}
