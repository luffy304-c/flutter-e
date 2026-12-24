import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniplan/l10n/app_localizations.dart';
import 'package:uniplan/models/study_task.dart';
import 'package:uniplan/utils/deadline.dart';

void main() {
  final now = DateTime(2026, 12, 24, 14);
  final ru = lookupAppLocalizations(const Locale('ru'));

  StudyTask due(DateTime deadline, {bool isDone = false}) {
    return StudyTask(
      title: 'Т',
      subject: 'П',
      deadline: deadline,
      isDone: isDone,
    );
  }

  test('поздний вечер и следующее утро — это один календарный день', () {
    expect(
      calendarDaysBetween(
        DateTime(2026, 12, 24, 23),
        DateTime(2026, 12, 25, 1),
      ),
      1,
    );
  });

  test('срочность зависит от срока и отметки «сделано»', () {
    expect(urgencyOf(due(DateTime(2026, 12, 24, 13)), now), Urgency.overdue);
    expect(urgencyOf(due(DateTime(2026, 12, 24, 23)), now), Urgency.today);
    expect(urgencyOf(due(DateTime(2026, 12, 31)), now), Urgency.week);
    expect(urgencyOf(due(DateTime(2027, 1, 1)), now), Urgency.later);
    expect(
      urgencyOf(due(DateTime(2026, 12, 1), isDone: true), now),
      Urgency.done,
    );
  });

  test('русские окончания в сроках', () {
    String text(int day, [int month = 12, int year = 2026]) =>
        timeLeftText(due(DateTime(year, month, day, 20)), now, ru);

    expect(text(24), 'Сегодня');
    expect(text(25), 'Завтра');
    expect(text(27), 'Через 3 дня');
    expect(text(31), 'Через 7 дней');
    expect(text(14, 1, 2027), 'Через 21 день');
    expect(text(23), 'Просрочено на 1 день');
    expect(text(19), 'Просрочено на 5 дней');
  });

  test('нагрузка на неделю не считает сделанные и далёкие задачи', () {
    final tasks = [
      due(DateTime(2026, 12, 24, 23)),
      due(DateTime(2026, 12, 26, 10)),
      due(DateTime(2026, 12, 26, 18)),
      due(DateTime(2026, 12, 26, 19), isDone: true),
      due(DateTime(2027, 1, 15)),
      due(DateTime(2026, 12, 20)),
    ];
    expect(weekLoad(tasks, now), [1, 0, 2, 0, 0, 0, 0]);
  });

  test('задача не меняется после записи в Firestore и чтения', () {
    final task = StudyTask(
      id: 'abc',
      title: 'Проект',
      subject: 'Flutter',
      description: 'Экран профиля',
      type: TaskType.project,
      priority: TaskPriority.high,
      deadline: DateTime(2026, 12, 28, 23, 59),
      isDone: true,
    );
    expect(StudyTask.fromFirestore('abc', task.toFirestore()), task);
  });

  test('неизвестные значения из базы не ломают чтение', () {
    final task = StudyTask.fromFirestore('x', {
      'title': 'Т',
      'type': 'webinar',
      'deadline': Timestamp.fromDate(now),
    });
    expect(task.type, TaskType.other);
    expect(task.priority, TaskPriority.medium);
    expect(task.subject, '');
  });
}
