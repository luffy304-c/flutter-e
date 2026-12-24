import 'package:equatable/equatable.dart';

import '../../models/study_task.dart';
import '../../utils/app_failure.dart';

enum TasksStatus { loading, success, failure }

class TasksState extends Equatable {
  const TasksState({
    this.status = TasksStatus.loading,
    this.tasks = const [],
    this.query = '',
    this.showDone = false,
    this.failure,
  });

  final TasksStatus status;

  /// Все задачи пользователя по возрастанию срока.
  final List<StudyTask> tasks;
  final String query;

  /// Какая половина списка открыта: сделанные или активные.
  final bool showDone;

  /// При status == failure — почему не загрузился список.
  /// В остальных случаях — почему не удалось последнее действие.
  final AppFailure? failure;

  List<StudyTask> get activeTasks => [
    for (final task in tasks)
      if (!task.isDone) task,
  ];

  int get doneCount => tasks.length - activeTasks.length;

  /// Список с учётом поиска и переключателя.
  List<StudyTask> get visibleTasks {
    final text = query.trim().toLowerCase();
    return [
      for (final task in tasks)
        if (task.isDone == showDone &&
            ('${task.title} ${task.subject}'.toLowerCase().contains(text)))
          task,
    ];
  }

  StudyTask? findById(String id) {
    for (final task in tasks) {
      if (task.id == id) return task;
    }
    return null;
  }

  TasksState copyWith({
    TasksStatus? status,
    List<StudyTask>? tasks,
    String? query,
    bool? showDone,
    AppFailure? failure,
  }) {
    return TasksState(
      status: status ?? this.status,
      tasks: tasks ?? this.tasks,
      query: query ?? this.query,
      showDone: showDone ?? this.showDone,
      failure: failure,
    );
  }

  @override
  List<Object?> get props => [status, tasks, query, showDone, failure];
}
