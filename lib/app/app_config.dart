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

  /// Адреса REST API. `10.0.2.2` — це `localhost` комп'ютера, видимий
  /// з Android-емулятора. Для телефона: `--dart-define=API_BASE_URL=...`.
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8088/api',
  );

  /// `remote` — REST API (Лаб. 5), `local` — лише пристрій (Лаб. 3–4).
  static const dataSource = String.fromEnvironment(
    'DATA_SOURCE',
    defaultValue: 'remote',
  );
}
