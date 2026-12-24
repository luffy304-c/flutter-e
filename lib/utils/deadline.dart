import '../l10n/app_localizations.dart';
import '../models/study_task.dart';

/// Насколько срочная задача. От этого зависит цвет карточки и группа в списке.
enum Urgency { overdue, today, week, later, done }

/// Разница в календарных днях: сегодня вечером и завтра утром — это 1 день.
/// Считаем в UTC, чтобы перевод часов не сбивал результат.
int calendarDaysBetween(DateTime from, DateTime to) {
  final start = DateTime.utc(from.year, from.month, from.day);
  final end = DateTime.utc(to.year, to.month, to.day);
  return end.difference(start).inDays;
}

bool isSameDay(DateTime a, DateTime b) => calendarDaysBetween(a, b) == 0;

Urgency urgencyOf(StudyTask task, DateTime now) {
  if (task.isDone) return Urgency.done;
  if (task.deadline.isBefore(now)) return Urgency.overdue;

  final days = calendarDaysBetween(now, task.deadline);
  if (days == 0) return Urgency.today;
  return days <= 7 ? Urgency.week : Urgency.later;
}

/// «Сегодня», «Завтра», «Через 5 дней», «Просрочено на 2 дня».
String timeLeftText(StudyTask task, DateTime now, AppLocalizations l10n) {
  if (task.isDone) return l10n.statusDone;

  final days = calendarDaysBetween(now, task.deadline);
  if (task.deadline.isBefore(now)) {
    return days == 0 ? l10n.overdueToday : l10n.overdueDays(-days);
  }
  if (days == 0) return l10n.today;
  if (days == 1) return l10n.tomorrow;
  return l10n.inDays(days);
}

/// Сколько невыполненных задач приходится на каждый из 7 дней от [start].
List<int> weekLoad(List<StudyTask> tasks, DateTime start) {
  final load = List.filled(7, 0);
  for (final task in tasks) {
    final day = calendarDaysBetween(start, task.deadline);
    if (!task.isDone && day >= 0 && day < 7) load[day]++;
  }
  return load;
}
