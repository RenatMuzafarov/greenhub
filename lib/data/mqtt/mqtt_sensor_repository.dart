import 'dart:async';
import 'dart:developer' as dev;
import 'dart:math';

import 'package:greenhub/data/mqtt/sensor_message_parser.dart';
import 'package:greenhub/domain/models/sensor_reading.dart';
import 'package:greenhub/domain/repositories/sensor_repository.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

/// Показники датчиків з MQTT-брокера (Publish/Subscribe).
///
/// Сервіс сам перепідключається після втрати мережі і повторно
/// підписується на топіки, тому UI лише слухає потоки.
class MqttSensorRepository implements ISensorRepository {
  MqttSensorRepository({
    required String host,
    required int port,
    required this.topic,
    required String clientId,
  }) : _client = MqttServerClient.withPort(host, clientId, port) {
    _client
      ..keepAlivePeriod = 20
      ..autoReconnect = true
      ..resubscribeOnAutoReconnect = true
      ..logging(on: false)
      ..onConnected = (() => _updateConnection(SensorConnection.connected))
      ..onAutoReconnect = (() => _updateConnection(SensorConnection.connecting))
      ..onAutoReconnected = (() =>
          _updateConnection(SensorConnection.connected))
      ..onDisconnected = (() =>
          _updateConnection(SensorConnection.disconnected))
      ..connectionMessage = MqttConnectMessage()
          .withClientIdentifier(clientId)
          .startClean();
  }

  final MqttServerClient _client;
  final String topic;
  final _readings = StreamController<SensorReading>.broadcast();
  final _state = StreamController<SensorConnection>.broadcast();
  final Map<SensorKind, SensorReading> _latest = {};
  StreamSubscription<List<MqttReceivedMessage<MqttMessage>>>? _updates;
  SensorConnection _current = SensorConnection.disconnected;
  Timer? _retry;
  int _attempt = 0;
  bool _wanted = false;

  @override
  Stream<SensorReading> watch() => _readings.stream;

  @override
  Stream<SensorConnection> get connection => _state.stream;

  @override
  SensorConnection get currentConnection => _current;

  @override
  Map<SensorKind, SensorReading> get latest => Map.unmodifiable(_latest);

  @override
  Future<void> connect() async {
    _wanted = true;
    if (_current != SensorConnection.disconnected) return;
    _retry?.cancel();
    _updateConnection(SensorConnection.connecting);
    try {
      await _client.connect();
    } on Exception catch (e) {
      dev.log('MQTT connect failed: $e', name: 'mqtt');
      _client.disconnect();
      _updateConnection(SensorConnection.disconnected);
      _scheduleRetry();
      return;
    }
    _attempt = 0;
    _client.subscribe(topic, MqttQos.atLeastOnce);
    await _updates?.cancel();
    _updates = _client.updates?.listen(_onMessages);
  }

  void _onMessages(List<MqttReceivedMessage<MqttMessage>> messages) {
    for (final m in messages) {
      final publish = m.payload as MqttPublishMessage;
      final payload = MqttPublishPayload.bytesToStringAsString(
        publish.payload.message,
      );
      final reading = SensorMessageParser.parse(m.topic, payload);
      if (reading == null) continue;
      _latest[reading.kind] = reading;
      _readings.add(reading);
    }
  }

  /// Перше підключення не вдалося (напр., старт без мережі): пробуємо
  /// ще раз через 2, 4, 8 … 30 с. Після успіху працює `autoReconnect`.
  void _scheduleRetry() {
    if (!_wanted) return;
    final seconds = min(30, 2 << min(_attempt, 4));
    _attempt++;
    _retry = Timer(Duration(seconds: seconds), connect);
  }

  void _updateConnection(SensorConnection state) {
    _current = state;
    if (!_state.isClosed) _state.add(state);
  }

  @override
  Future<void> disconnect() async {
    _wanted = false;
    _retry?.cancel();
    await _updates?.cancel();
    _updates = null;
    _client.disconnect();
  }
}
