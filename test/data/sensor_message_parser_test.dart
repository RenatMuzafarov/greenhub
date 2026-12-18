import 'package:flutter_test/flutter_test.dart';
import 'package:greenhub/data/mqtt/sensor_message_parser.dart';
import 'package:greenhub/domain/models/sensor_reading.dart';

void main() {
  const prefix = 'greenhub/test/sensor';

  test('число в payload', () {
    final r = SensorMessageParser.parse('$prefix/temperature', '24.6');
    expect(r?.kind, SensorKind.temperature);
    expect(r?.value, 24.6);
  });

  test('JSON у payload', () {
    final r = SensorMessageParser.parse(
      '$prefix/soil_moisture',
      '{"value": 41, "unit": "%"}',
    );
    expect(r?.kind, SensorKind.soilMoisture);
    expect(r?.value, 41);
  });

  test('невідомий топік і сміття ігноруються', () {
    expect(SensorMessageParser.parse('$prefix/pressure', '1'), isNull);
    expect(SensorMessageParser.parse('$prefix/light', 'abc'), isNull);
    expect(SensorMessageParser.parse('$prefix/light', '{"v": 1}'), isNull);
    expect(SensorMessageParser.parse('$prefix/light', 'NaN'), isNull);
  });
}
