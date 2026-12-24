import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:uniplan/app.dart';
import 'package:uniplan/l10n/app_localizations.dart';
import 'package:uniplan/models/holiday.dart';
import 'package:uniplan/models/study_task.dart';
import 'package:uniplan/models/user_profile.dart';
import 'package:uniplan/repositories/auth_repository.dart';
import 'package:uniplan/repositories/holidays_repository.dart';
import 'package:uniplan/repositories/profile_repository.dart';
import 'package:uniplan/repositories/settings_repository.dart';
import 'package:uniplan/repositories/tasks_repository.dart';
import 'package:uniplan/services/holidays_api.dart';
import 'package:uniplan/services/notification_service.dart';

/// Подставные версии Firebase и API. Данные живут в памяти теста.

/// Отдаёт подписчику текущее значение и все следующие, как Firestore.
class LiveValue<T> {
  LiveValue(this._value);

  T _value;
  final _changes = StreamController<T>.broadcast();

  T get value => _value;
  set value(T value) {
    _value = value;
    _changes.add(value);
  }

  void addError(Object error) => _changes.addError(error);

  Stream<T> watch() async* {
    yield _value;
    yield* _changes.stream;
  }
}

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AppUser? user}) : session = LiveValue(user);

  static const student = AppUser(id: 'u1', email: 'student@test.kz');

  final LiveValue<AppUser?> session;
  Object? error;

  @override
  Stream<AppUser?> watchUser() => session.watch();

  @override
  Future<void> signIn(String email, String password) async {
    if (error != null) throw error!;
    session.value = AppUser(id: 'u1', email: email);
  }

  @override
  Future<AppUser> register(String email, String password) async {
    if (error != null) throw error!;
    return session.value = AppUser(id: 'u1', email: email);
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    if (error != null) throw error!;
  }

  @override
  Future<void> signOut() async => session.value = null;
}

class FakeTasksRepository implements TasksRepository {
  FakeTasksRepository([List<StudyTask> tasks = const []])
    : data = LiveValue(tasks);

  final LiveValue<List<StudyTask>> data;
  Object? error;
  var _nextId = 100;

  @override
  Stream<List<StudyTask>> watchTasks(String userId) => data.watch();

  @override
  Future<void> saveTask(String userId, StudyTask task) async {
    if (error != null) throw error!;
    final saved = task.id.isEmpty ? task.copyWith(id: '${_nextId++}') : task;
    data.value = [
      for (final other in data.value)
        if (other.id != saved.id) other,
      saved,
    ]..sort((a, b) => a.deadline.compareTo(b.deadline));
  }

  @override
  Future<void> setDone(String userId, String taskId, bool isDone) async {
    if (error != null) throw error!;
    data.value = [
      for (final task in data.value)
        task.id == taskId ? task.copyWith(isDone: isDone) : task,
    ];
  }

  @override
  Future<void> deleteTask(String userId, String taskId) async {
    if (error != null) throw error!;
    data.value = [
      for (final task in data.value)
        if (task.id != taskId) task,
    ];
  }
}

class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository([UserProfile profile = const UserProfile()])
    : data = LiveValue(profile);

  final LiveValue<UserProfile> data;
  final tokens = <String>{};

  @override
  Stream<UserProfile> watchProfile(String userId) => data.watch();

  @override
  Future<void> saveProfile(String userId, UserProfile profile) async =>
      data.value = profile;

  @override
  Future<void> addDeviceToken(String userId, String token) async =>
      tokens.add(token);

  @override
  Future<void> removeDeviceToken(String userId, String token) async =>
      tokens.remove(token);
}

class FakeHolidaysApi implements HolidaysApi {
  FakeHolidaysApi(this.holidays);

  List<Holiday>? holidays;
  Object? error;

  @override
  Future<List<Holiday>?> getPublicHolidays(int year, String country) async {
    if (error != null) throw error!;
    return holidays;
  }
}

class FakeNotificationService implements NotificationService {
  final taps = StreamController<String>.broadcast();
  List<StudyTask> scheduled = [];

  @override
  Stream<String> get openedTaskIds => taps.stream;

  @override
  Stream<String> get tokenChanges => const Stream.empty();

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<String?> getToken() async => 'test-token';

  @override
  Future<void> scheduleReminders(
    List<StudyTask> tasks,
    AppLocalizations l10n,
  ) async => scheduled = [
    for (final task in tasks)
      if (!task.isDone) task,
  ];

  @override
  Future<void> cancelReminders() async => scheduled = [];
}

/// Полный набор подставных зависимостей и приложение поверх них.
class TestApp {
  TestApp._(this.preferences, this.auth, this.tasks, this.profiles, this.api);

  final SharedPreferences preferences;
  final FakeAuthRepository auth;
  final FakeTasksRepository tasks;
  final FakeProfileRepository profiles;
  final FakeHolidaysApi api;
  final notifications = FakeNotificationService();

  static Future<TestApp> create({
    bool isSignedIn = true,
    List<StudyTask> tasks = const [],
    List<Holiday>? holidays = const [],
    Map<String, Object> savedSettings = const {},
  }) async {
    SharedPreferences.setMockInitialValues(savedSettings);
    return TestApp._(
      await SharedPreferences.getInstance(),
      FakeAuthRepository(user: isSignedIn ? FakeAuthRepository.student : null),
      FakeTasksRepository(tasks),
      FakeProfileRepository(
        const UserProfile(name: 'Айгерим Серик', group: 'ИС-401'),
      ),
      FakeHolidaysApi(holidays),
    );
  }

  UniPlanApp build() {
    return UniPlanApp(
      settings: SettingsRepository(preferences),
      auth: auth,
      profiles: profiles,
      tasks: tasks,
      holidays: HolidaysRepository(api, preferences),
      notifications: notifications,
    );
  }
}

StudyTask makeTask({
  String id = 't1',
  String title = 'Лабораторная 5',
  String subject = 'Базы данных',
  String description = '',
  Duration dueIn = const Duration(days: 3),
  TaskType type = TaskType.lab,
  TaskPriority priority = TaskPriority.medium,
  bool isDone = false,
}) {
  return StudyTask(
    id: id,
    title: title,
    subject: subject,
    description: description,
    type: type,
    priority: priority,
    deadline: DateTime.now().add(dueIn),
    isDone: isDone,
  );
}
