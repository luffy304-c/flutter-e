# UniPlan

Мобильный планировщик учебных задач и дедлайнов для студентов.

**Авторы:** Балагазов Эмир Берикович (группа 23.316), Советов Тамирлан, Тлеубаев Динмухаммед
**Дисциплина:** Разработка приложений для мобильных устройств на Flutter/Dart
**Тема 1:** Мобильный планировщик учебных задач и дедлайнов

## Что умеет

- Регистрация, вход, восстановление пароля и сохранение сессии.
- Учебные задачи: создание, изменение, отметка о выполнении, удаление с возвратом, поиск.
- Нагрузка на неделю: видно, на какие дни пришлось несколько дедлайнов.
- Календарь с дедлайнами и праздниками Казахстана.
- Push-уведомления и напоминания за сутки до срока.
- Казахский, русский и английский языки, светлая и тёмная тема.
- Профиль с именем и группой.

## Экраны

| Главная | Задачи | Календарь | Профиль |
|---|---|---|---|
| ![Главная](docs/screenshots/home.png) | ![Задачи](docs/screenshots/tasks.png) | ![Календарь](docs/screenshots/calendar.png) | ![Профиль](docs/screenshots/profile.png) |

| Вход | Задача | Форма | Казахский, тёмная тема |
|---|---|---|---|
| ![Вход](docs/screenshots/login.png) | ![Задача](docs/screenshots/details.png) | ![Форма](docs/screenshots/form.png) | ![Казахский, тёмная тема](docs/screenshots/tasks_dark_kk.png) |

## Технологии

| Задача | Решение |
|---|---|
| Интерфейс | Flutter, Material 3 |
| Состояние | flutter_bloc (Cubit), equatable |
| Вход | firebase_auth |
| База данных | cloud_firestore |
| Уведомления | firebase_messaging, flutter_local_notifications |
| Сеть | dio, retrofit, json_serializable |
| Настройки на устройстве | shared_preferences |
| Языки | flutter_localizations, intl, ARB-файлы |

## Структура

```
lib/
  main.dart        запуск: Firebase, настройки, зависимости
  app.dart         тема, язык, общие кубиты
  screens/         экраны
  widgets/         переиспользуемые части интерфейса
  bloc/            кубиты и состояния
  repositories/    доступ к данным: Firebase, API, SharedPreferences
  services/        HTTP-клиент, описание API, уведомления
  models/          задача, профиль, праздник
  utils/           тема, ошибки, проверки полей, расчёт сроков
  l10n/            переводы
```

Данные идут в одну сторону: экран вызывает метод кубита, кубит обращается к репозиторию, репозиторий к Firebase или API, а новое состояние возвращается на экран.

### Данные в Firestore

```
users/{uid}                 name, group, fcmTokens[], updatedAt
users/{uid}/tasks/{taskId}  title, subject, description, type, priority,
                            deadline, isDone, createdAt, updatedAt
```

Правила в `firestore.rules` разрешают студенту читать и менять только свои документы.

## Запуск

Нужны Flutter 3.47 или новее и Android-устройство либо эмулятор с сервисами Google.

1. Подключи Firebase по инструкции [docs/FIREBASE.md](docs/FIREBASE.md). Файл `google-services.json` в репозиторий не входит.
2. Выполни команды:

```bash
flutter pub get
dart run build_runner build
flutter run
```

Тесты: `flutter test`. Сквозной сценарий на эмуляторе с локальным Firebase описан в `.github/workflows/device.yml` и запускается при каждом изменении.

APK: `flutter build apk --release`

## API

Праздники загружаются из открытого [Nager.Date API](https://date.nager.at): `GET /api/v3/PublicHolidays/{год}/KZ`. Ключ не нужен. Последний ответ сохраняется на телефоне и показывается без сети.

## Известные ограничения

- Приложение настроено и проверяется только на Android. Для push на iOS нужен платный аккаунт Apple Developer.
- Напоминания ставятся неточным будильником Android и могут прийти на несколько минут позже.
- Файлы к задачам прикреплять нельзя.

## Источники

- Документация [Flutter](https://docs.flutter.dev), [Firebase](https://firebase.google.com/docs/flutter/setup), [bloc](https://bloclibrary.dev), [retrofit](https://pub.dev/packages/retrofit).
- Шрифты Onest и Unbounded, лицензия SIL OFL 1.1 (`assets/fonts/OFL.txt`).
- Код и тексты подготовлены с помощью ИИ-ассистента Claude (Anthropic).
