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
