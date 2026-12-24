import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../bloc/tasks/tasks_cubit.dart';
import '../bloc/tasks/tasks_state.dart';
import '../l10n/app_localizations.dart';
import '../models/study_task.dart';
import '../utils/app_theme.dart';
import '../utils/deadline.dart';
import '../utils/messages.dart';
import '../utils/task_labels.dart';
import '../widgets/day_leaf.dart';
import 'task_form_screen.dart';

/// Одна задача целиком. Следит за TasksCubit, поэтому после изменения
/// показывает свежие данные.
class TaskDetailsScreen extends StatelessWidget {
  const TaskDetailsScreen({super.key, required this.taskId, this.heroTag});

  final String taskId;
  final String? heroTag;

  /// Новый экран живёт вне дерева вкладок, поэтому передаём ему тот же кубит.
  static void open(BuildContext context, String taskId, {String? heroTag}) {
    final cubit = context.read<TasksCubit>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: TaskDetailsScreen(taskId: taskId, heroTag: heroTag),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, StudyTask task) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<TasksCubit>();
    final navigator = Navigator.of(context);

    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteTaskTitle),
        content: Text(l10n.deleteTaskText(task.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (isConfirmed != true) return;

    navigator.pop();
    if (await cubit.delete(task) && navigator.mounted) {
      showMessage(navigator.context, l10n.taskDeleted);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<TasksCubit, TasksState>(
      // После удаления оставляем на экране последнюю версию,
      // пока он закрывается.
      buildWhen: (_, state) => state.findById(taskId) != null,
      builder: (context, state) {
        final task = state.findById(taskId);
        if (task == null) return Scaffold(appBar: AppBar());

        return Scaffold(
          appBar: AppBar(
            actions: [
              IconButton(
                tooltip: l10n.edit,
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => TaskFormScreen.open(context, task: task),
              ),
              IconButton(
                tooltip: l10n.delete,
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () => _confirmDelete(context, task),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: _Content(task: task, heroTag: heroTag),
          bottomNavigationBar: SafeArea(
            minimum: const EdgeInsets.all(16),
            child: task.isDone
                ? OutlinedButton.icon(
                    icon: const Icon(Icons.undo_rounded),
                    label: Text(l10n.markActive),
                    onPressed: () =>
                        context.read<TasksCubit>().toggleDone(task),
                  )
                : FilledButton.icon(
                    icon: const Icon(Icons.check_rounded),
                    label: Text(l10n.markDone),
                    onPressed: () =>
                        context.read<TasksCubit>().toggleDone(task),
                  ),
          ),
        );
      },
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.task, required this.heroTag});

  final StudyTask task;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final now = DateTime.now();
    final color = context.urgencyColors.of(urgencyOf(task, now));
    final leaf = Material(
      type: MaterialType.transparency,
      child: DayLeaf(date: task.deadline, color: color, size: 96),
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Row(
          children: [
            heroTag == null ? leaf : Hero(tag: heroTag!, child: leaf),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    timeLeftText(task, now, l10n),
                    style: theme.textTheme.titleLarge?.copyWith(color: color),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${DateFormat.MMMMEEEEd(languageCode).format(task.deadline)}, '
                    '${DateFormat.Hm().format(task.deadline)}',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        Text(task.title, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 20),
        Card(
          child: Column(
            children: [
              _InfoRow(
                icon: Icons.menu_book_rounded,
                label: l10n.subject,
                value: task.subject,
              ),
              const Divider(),
              _InfoRow(
                icon: Icons.category_outlined,
                label: l10n.taskType,
                value: task.type.label(l10n),
              ),
              const Divider(),
              _InfoRow(
                icon: Icons.flag_outlined,
                label: l10n.priority,
                value: task.priority.label(l10n),
              ),
            ],
          ),
        ),
        if (task.description.isNotEmpty) ...[
          const SizedBox(height: 20),
          SelectableText(
            task.description,
            style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
          ),
        ],
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 12),
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
