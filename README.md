# GreenHub

Мобільний застосунок на Flutter для моніторингу та керування «розумною
теплицею» (IoT). Репозиторій ведеться в межах лабораторних робіт з дисципліни
«Розроблення мобільних додатків».

## Лабораторна робота №1 — інтерактивний лічильник

Екран лічильника з полем введення та валідацією:

| Введення | Результат |
|----------|-----------|
| ціле число (`5`, `-3`, `+12`) | додається до лічильника |
| `Avada Kedavra` (точний збіг) | лічильник скидається до `0` |
| будь-що інше (`abc`, `1.5`, порожньо) | стан не змінюється, показується SnackBar і текст помилки під полем |

Розбір введення винесено у чисту функцію `CounterCommand.parse`
(`lib/counter/counter_command.dart`), яка повертає одну з трьох команд
(`AddCommand`, `ResetCommand`, `InvalidCommand`) — sealed-ієрархія гарантує,
що UI обробляє всі варіанти.

## Лабораторна робота №2 — UI-шар і навігація

* 4 екрани: `LoginScreen`, `RegistrationScreen`, `DashboardScreen`,
  `ProfileScreen` (`lib/screens/`).
* Іменовані маршрути (`lib/app/app_routes.dart`): `push`, `pop`,
  `pushReplacement`, `pushNamedAndRemoveUntil` для виходу з акаунта.
* Дизайн-система (`lib/theme/`): палітра `AppColors`, відступи `AppSpacing`,
  тема `AppTheme` (Material 3).
* Перевикористовувані віджети (`lib/widgets/`): `AuthScaffold`,
  `AppTextField`, `AdaptiveGrid`, `SensorCard`, `DeviceTile`, `IconBadge` …
* Адаптивність: `LayoutBuilder` + `AdaptiveGrid` (2 колонки датчиків на
  телефоні, 4 — на планшеті), `ConstrainedBox` для форм, прокрутка замість
  overflow. `test/responsive_test.dart` перевіряє 4 екрани × 4 розміри.
* Усі дані — статичні заглушки (`lib/data/mock_data.dart`).

## Лабораторна робота №3 — бізнес-логіка та локальне сховище

Архітектура з трьох шарів:

```
lib/
├── app/        # composition root (AppDependencies), маршрути, MaterialApp
├── domain/     # моделі, контракти репозиторіїв, валідатори — без Flutter
├── data/       # реалізації контрактів: SharedPreferences, SQLite, mock
└── features/   # екрани та віджети (auth, dashboard, profile, shared)
```

* `IAuthRepository` → `LocalAuthRepository` (`SharedPreferencesAsync`);
  пароль зберігається як SHA-256 із випадковою «сіллю», не у відкритому вигляді.
* `IDeviceRepository` → `SqfliteDeviceRepository` (SQLite, таблиця `devices`,
  індекс за власником).
* Валідація (`domain/validators.dart`): email з `@` і доменом; пароль ≥ 8
  символів, літери + цифри; ім'я без цифр; підтвердження пароля.
* CRUD пристроїв на головному екрані: додавання й редагування (bottom sheet),
  перемикання, видалення з підтвердженням; стан — `StatefulWidget` + `setState`.
* Асинхронні операції з `CircularProgressIndicator` (`LoadingButton`).
* Тести: валідатори, репозиторії (in-memory SharedPreferences, SQLite через
  `sqflite_common_ffi`), віджет-тести на fake-репозиторіях та E2E-сценарій
  `integration_test/auth_and_devices_test.dart` для реального емулятора:

```bash
flutter test integration_test -d <device-id>
```

## Лабораторна робота №4 — сесія, MQTT і стан мережі

* **Сесія та автологін.** Після входу створюється `Session` (випадковий
  токен 256 біт + термін дії 30 днів) і зберігається у
  `flutter_secure_storage` (Android Keystore / iOS Keychain). При запуску
  `main()` перевіряє сесію і одразу відкриває головний екран; прострочена
  сесія видаляється. Вихід — лише після діалогу підтвердження.
* **MQTT.** `MqttSensorRepository` підписується на
  `greenhub/gh-7d2c/sensor/+` (брокер `broker.hivemq.com:1883`), розбирає
  повідомлення (`SensorMessageParser`, число або JSON) і віддає потік
  `Stream<SensorReading>` та стан підключення. Після втрати мережі —
  автоматичне перепідключення; якщо перше підключення не вдалося — повтор
  через 2, 4, 8 … 30 с.
* **Мережа.** `ConnectivityNetworkMonitor` = `connectivity_plus` + реальна
  перевірка DNS (Wi-Fi без Інтернету теж вважається офлайном). Без мережі:
  червона плашка на всіх екранах, вхід/реєстрація блокуються, а автологін
  працює з попередженням «Офлайн-режим».
* Усі `StreamSubscription` скасовуються в `dispose()`; `print` не
  використовується (лінтер `avoid_print`), лише `dart:developer` `log`.

Імітатор датчиків (Python, `paho-mqtt`):

```bash
pip install paho-mqtt
python tools/sensor_publisher.py            # нормальні значення
python tools/sensor_publisher.py --alarm    # перегрів, «Поза нормою!»
```

Параметри брокера можна змінити під час збирання:
`--dart-define=MQTT_HOST=... --dart-define=MQTT_TOPIC_PREFIX=...`.

## Лабораторна робота №5 — REST API та offline-first

Власний сервер `backend/` (Dart, `shelf` + `shelf_router`):

| Метод | Шлях | Опис |
|---|---|---|
| POST | `/api/auth/register` | реєстрація → `{token, user}` (201, 409, 422) |
| POST | `/api/auth/login` | вхід → JWT (200, 401) |
| GET / PATCH | `/api/me` | профіль поточного користувача |
| GET / POST | `/api/devices` | список / створення пристрою |
| PUT / DELETE | `/api/devices/{id}` | зміна / видалення (лише власник) |

* JWT HS256 (`backend/lib/src/jwt.dart`), паролі — PBKDF2-HMAC-SHA256
  з сіллю; помилки завжди у форматі `{"error": "..."}`.
* Клієнт: `dio` з перехоплювачами (офлайн-перевірка, `Authorization:
  Bearer`, журнал), помилки перетворюються на `NetworkException` /
  `ServerException`.
* `RemoteAuthRepository`, `RemoteDeviceRepository` реалізують ті самі
  інтерфейси, що й локальні сховища; вибір — у `AppDependencies`
  (`--dart-define=DATA_SOURCE=local` повертає локальний режим).
* **Offline-first:** `OfflineFirstDeviceRepository` бере дані з сервера й
  оновлює кеш SQLite; без мережі показує кеш, а зміни блокує з
  повідомленням. Профіль теж кешується — автологін працює офлайн.
* Головний екран — `FutureBuilder` зі станами «Завантаження / Помилка
  (кнопка «Повторити») / Дані».
* HTTP без TLS дозволено лише в debug-збірці (`src/debug/AndroidManifest.xml`).

Запуск сервера:

```bash
cd backend
dart pub get
dart run bin/server.dart          # http://0.0.0.0:8088/api
```

Емулятор Android звертається до комп'ютера за адресою `10.0.2.2`
(значення за замовчуванням). Для реального телефона в тій самій мережі:
`flutter run --dart-define=API_BASE_URL=http://<IP-комп'ютера>:8088/api`.

## Лабораторна робота №6 — State Management (Cubit + get_it)

* **flutter_bloc / Cubit.** Кожна область має свій кубіт з незмінним
  станом (`Equatable`, `copyWith`, `List.unmodifiable`):
  `SessionCubit` (сесія, автологін, вихід, 401 → примусовий вихід),
  `NetworkCubit`, `LoginCubit` / `RegistrationCubit` (поля, валідація,
  видимість пароля), `DevicesCubit` (завантаження + CRUD), `SensorsCubit`
  (MQTT), `DeviceFormCubit`, `NameFormCubit`.
* **UI без стану:** 100% віджетів — `StatelessWidget`, `setState` у UI
  відсутній; віджети викликають лише методи кубітів (жодного репозиторію).
  `BlocBuilder` / `BlocConsumer` замінили `FutureBuilder`.
* **DI — get_it** (`lib/app/di.dart`): сервіси й глобальні кубіти —
  singleton, кубіти екранів — factory (закриваються разом з `BlocProvider`,
  підписки скасовуються в `close()`).
* **Навігація за станом:** після входу/виходу маршрути змінює слухач
  `SessionCubit` у корені застосунку, а не екрани.
* `AppBlocObserver` пише в журнал кожен перехід стану (лише debug; пароль
  у `toString()` прихований).
* Тести кубітів — `bloc_test` (`test/cubits`), віджет-тести працюють на
  фейках, зареєстрованих у get_it.

## Лабораторна робота №7 — власний нативний плагін

Ліхтарик реалізовано окремим плагіном **`greenhub_flashlight`** (окремий
репозиторій) і підключено як git-залежність з тегом `v1.0.0`:

* Kotlin + Camera2 `CameraManager.setTorchMode`, перевірка
  `FEATURE_CAMERA_FLASH`, `TorchCallback`, вимкнення при закритті;
* типобезпечний канал Dart ↔ Kotlin (Pigeon);
* iOS / Web → `FlashlightException(unsupportedPlatform)`, а не краш.

У застосунку: `IFlashlight` (домен) → `PluginFlashlight` (адаптер) →
`FlashlightCubit` → віджет `FlashlightEasterEgg`.

**Пасхалка:** довге натискання на листок у картці «Моя теплиця» вмикає
ліхтарик (нічний огляд рослин); значок стає жовтим ліхтариком. Якщо
спалаху немає або платформа не Android — діалог «Ліхтарик недоступний».

## Запуск

```bash
flutter pub get
flutter run
```

## Перевірки якості

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze --fatal-infos --fatal-warnings
flutter test
```

Ті самі кроки автоматично виконує GitHub Actions
(`.github/workflows/validation.yaml`) для кожного Pull Request у `main`.
