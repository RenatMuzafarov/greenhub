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
