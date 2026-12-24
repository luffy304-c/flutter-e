import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../l10n/app_localizations.dart';
import '../../models/study_task.dart';
import '../../repositories/settings_repository.dart';
import '../../repositories/tasks_repository.dart';
import '../../services/notification_service.dart';
import '../../utils/app_failure.dart';
import 'tasks_state.dart';

/// Главная бизнес-функция: задачи и дедлайны.
class TasksCubit extends Cubit<TasksState> {
  TasksCubit({
    required TasksRepository tasks,
    required SettingsRepository settings,
    required NotificationService notifications,
    required String userId,
  }) : _tasks = tasks,
       _settings = settings,
       _notifications = notifications,
       _userId = userId,
       super(TasksState(showDone: settings.loadShowDone())) {
    load();
  }

  final TasksRepository _tasks;
  final SettingsRepository _settings;
  final NotificationService _notifications;
  final String _userId;
  StreamSubscription<List<StudyTask>>? _subscription;

  /// Подписка на Firestore: любое изменение в базе само обновит экран.
  /// Этот же метод вызывает кнопка «Повторить».
  void load() {
    _subscription?.cancel();
    emit(state.copyWith(status: TasksStatus.loading));
    _subscription = _tasks
        .watchTasks(_userId)
        .listen(
          (tasks) =>
              emit(state.copyWith(status: TasksStatus.success, tasks: tasks)),
          onError: (Object error) => emit(
            state.copyWith(
              status: TasksStatus.failure,
              failure: AppFailure.from(error),
            ),
          ),
        );
  }

  /// Возвращает true, если задача сохранена и форму можно закрыть.
  Future<bool> save(StudyTask task) {
    return _run(() => _tasks.saveTask(_userId, task));
  }

  Future<bool> toggleDone(StudyTask task) {
    return _run(() => _tasks.setDone(_userId, task.id, !task.isDone));
  }

  Future<bool> delete(StudyTask task) {
    // Убираем карточку сразу, не дожидаясь базы. Если сервер откажет,
    // Firestore пришлёт список заново, и задача вернётся на место.
    emit(
      state.copyWith(
        tasks: [
          for (final other in state.tasks)
            if (other.id != task.id) other,
        ],
      ),
    );
    return _run(() => _tasks.deleteTask(_userId, task.id));
  }

  void search(String query) => emit(state.copyWith(query: query));

  Future<void> setShowDone(bool showDone) async {
    emit(state.copyWith(showDone: showDone));
    await _settings.saveShowDone(showDone);
  }

  /// Переставляет напоминания после изменения задач, языка или настройки.
  Future<void> syncReminders({
    required bool enabled,
    required AppLocalizations l10n,
  }) async {
    try {
      if (enabled) {
        await _notifications.scheduleReminders(state.tasks, l10n);
      } else {
        await _notifications.cancelReminders();
      }
    } catch (error) {
      // Без напоминаний приложение остаётся рабочим, поэтому не прерываем.
      addError(error);
    }
  }

  Future<bool> _run(Future<void> Function() action) async {
    try {
      await action();
      return true;
    } catch (error) {
      if (!isClosed) emit(state.copyWith(failure: AppFailure.from(error)));
      return false;
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
