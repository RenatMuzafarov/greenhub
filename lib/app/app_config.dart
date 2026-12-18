/// Налаштування зовнішніх сервісів.
///
/// Значення можна перевизначити під час збирання:
/// `flutter run --dart-define=MQTT_HOST=192.168.0.10`.
abstract final class AppConfig {
  static const mqttHost = String.fromEnvironment(
    'MQTT_HOST',
    defaultValue: 'broker.hivemq.com',
  );
  static const mqttPort = int.fromEnvironment('MQTT_PORT', defaultValue: 1883);

  /// Унікальний префікс, щоб на публічному брокері не отримувати чужі дані.
  static const topicPrefix = String.fromEnvironment(
    'MQTT_TOPIC_PREFIX',
    defaultValue: 'greenhub/gh-7d2c',
  );

  /// Топіки датчиків: `<prefix>/sensor/<kind>`, напр. `.../sensor/temperature`.
  static String get sensorTopics => '$topicPrefix/sensor/+';

  static const sessionLifetime = Duration(days: 30);
}
