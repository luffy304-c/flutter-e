import '../l10n/app_localizations.dart';
import '../models/study_task.dart';
import 'deadline.dart';

/// Переводы значений enum на язык интерфейса.
extension TaskTypeLabel on TaskType {
  String label(AppLocalizations l10n) {
    return switch (this) {
      TaskType.homework => l10n.typeHomework,
      TaskType.lab => l10n.typeLab,
      TaskType.project => l10n.typeProject,
      TaskType.exam => l10n.typeExam,
      TaskType.other => l10n.typeOther,
    };
  }
}

extension TaskPriorityLabel on TaskPriority {
  String label(AppLocalizations l10n) {
    return switch (this) {
      TaskPriority.low => l10n.priorityLow,
      TaskPriority.medium => l10n.priorityMedium,
      TaskPriority.high => l10n.priorityHigh,
    };
  }
}

extension UrgencyLabel on Urgency {
  String label(AppLocalizations l10n) {
    return switch (this) {
      Urgency.overdue => l10n.groupOverdue,
      Urgency.today => l10n.groupToday,
      Urgency.week => l10n.groupWeek,
      Urgency.later => l10n.groupLater,
      Urgency.done => l10n.done,
    };
  }
}
