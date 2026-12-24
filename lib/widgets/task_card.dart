import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../bloc/tasks/tasks_cubit.dart';
import '../l10n/app_localizations.dart';
import '../models/study_task.dart';
import '../screens/task_details_screen.dart';
import '../utils/app_theme.dart';
import '../utils/deadline.dart';
import '../utils/task_labels.dart';
import 'day_leaf.dart';
import 'done_button.dart';

/// Карточка задачи для всех списков.
class TaskCard extends StatelessWidget {
  const TaskCard({super.key, required this.task, required this.heroScope});

  final StudyTask task;

  /// Одна задача видна сразу на нескольких вкладках, а метки Hero
  /// не должны повторяться, поэтому добавляем к ним имя экрана.
  final String heroScope;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final now = DateTime.now();
    final color = context.urgencyColors.of(urgencyOf(task, now));
    final heroTag = '$heroScope-${task.id}';
    final time = DateFormat.Hm().format(task.deadline);

    return Card(
      child: InkWell(
        onTap: () => TaskDetailsScreen.open(context, task.id, heroTag: heroTag),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
          child: Row(
            children: [
              Hero(
                tag: heroTag,
                child: Material(
                  type: MaterialType.transparency,
                  child: DayLeaf(date: task.deadline, color: color),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        height: 1.25,
                        color: task.isDone
                            ? theme.colorScheme.onSurfaceVariant
                            : null,
                        decoration: task.isDone
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${task.subject} · ${task.type.label(l10n)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        if (task.priority == TaskPriority.high &&
                            !task.isDone) ...[
                          Icon(
                            Icons.flag_rounded,
                            size: 16,
                            color: color,
                            semanticLabel: l10n.priorityHigh,
                          ),
                          const SizedBox(width: 4),
                        ],
                        Flexible(
                          child: Text(
                            '${timeLeftText(task, now, l10n)}, $time',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: color,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              DoneButton(
                isDone: task.isDone,
                onPressed: () => context.read<TasksCubit>().toggleDone(task),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
