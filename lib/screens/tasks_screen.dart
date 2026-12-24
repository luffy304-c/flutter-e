import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/tasks/tasks_cubit.dart';
import '../bloc/tasks/tasks_state.dart';
import '../l10n/app_localizations.dart';
import '../models/study_task.dart';
import '../utils/app_theme.dart';
import '../utils/deadline.dart';
import '../utils/messages.dart';
import '../utils/task_labels.dart';
import '../widgets/appear.dart';
import '../widgets/state_view.dart';
import '../widgets/task_card.dart';
import 'task_form_screen.dart';

/// Все задачи: поиск, активные и сделанные, группы по срочности.
class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _search.clear();
    context.read<TasksCubit>().search('');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabTasks)),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add-task',
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.addTask),
        onPressed: () => TaskFormScreen.open(context),
      ),
      body: BlocBuilder<TasksCubit, TasksState>(
        builder: (context, state) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: TextField(
                  controller: _search,
                  textInputAction: TextInputAction.search,
                  onChanged: context.read<TasksCubit>().search,
                  decoration: InputDecoration(
                    hintText: l10n.searchHint,
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: state.query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: l10n.clearSearch,
                            icon: const Icon(Icons.close_rounded),
                            onPressed: _clearSearch,
                          ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<bool>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(value: false, label: Text(l10n.active)),
                      ButtonSegment(value: true, label: Text(l10n.done)),
                    ],
                    selected: {state.showDone},
                    onSelectionChanged: (selection) => context
                        .read<TasksCubit>()
                        .setShowDone(selection.first),
                  ),
                ),
              ),
              Expanded(child: _buildList(state, l10n)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildList(TasksState state, AppLocalizations l10n) {
    if (state.status == TasksStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.status == TasksStatus.failure) {
      return SingleChildScrollView(
        child: StateView.failure(
          state.failure,
          l10n: l10n,
          onRetry: context.read<TasksCubit>().load,
        ),
      );
    }

    final tasks = state.visibleTasks;
    if (tasks.isEmpty) {
      return SingleChildScrollView(child: _buildEmpty(state, l10n));
    }

    // Раскладываем задачи по группам. Порядок групп задан в enum Urgency.
    final now = DateTime.now();
    final groups = <Urgency, List<StudyTask>>{};
    for (final task in tasks) {
      groups.putIfAbsent(urgencyOf(task, now), () => []).add(task);
    }

    var order = 0;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
      children: [
        for (final urgency in Urgency.values)
          if (groups[urgency] case final group?) ...[
            if (urgency == Urgency.done)
              const SizedBox(height: 12)
            else
              _GroupTitle(urgency: urgency, count: group.length),
            for (final task in group)
              Padding(
                key: ValueKey(task.id),
                padding: const EdgeInsets.only(bottom: 10),
                child: Appear(
                  order: order++,
                  child: _SwipeToDelete(task: task),
                ),
              ),
          ],
      ],
    );
  }

  Widget _buildEmpty(TasksState state, AppLocalizations l10n) {
    if (state.query.trim().isNotEmpty) {
      return StateView(
        icon: Icons.search_off_rounded,
        title: l10n.nothingFound,
        message: l10n.nothingFoundText,
        actionLabel: l10n.clearSearch,
        onAction: _clearSearch,
      );
    }
    return state.showDone
        ? StateView(
            icon: Icons.task_alt_rounded,
            title: l10n.noDoneTitle,
            message: l10n.noDoneText,
          )
        : StateView(
            icon: Icons.assignment_outlined,
            title: l10n.noTasksTitle,
            message: l10n.noTasksText,
          );
  }
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle({required this.urgency, required this.count});

  final Urgency urgency;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.titleMedium;

    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 10),
      child: Row(
        children: [
          Flexible(
            child: Text(
              urgency.label(AppLocalizations.of(context)),
              style: style?.copyWith(color: context.urgencyColors.of(urgency)),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$count',
            style: style?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// Удаление свайпом влево. Случайное удаление можно вернуть.
class _SwipeToDelete extends StatelessWidget {
  const _SwipeToDelete({required this.task});

  final StudyTask task;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return Dismissible(
      key: ValueKey('swipe-${task.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: colors.error,
          borderRadius: BorderRadius.circular(AppTheme.radius),
        ),
        child: Icon(Icons.delete_outline_rounded, color: colors.surface),
      ),
      onDismissed: (_) {
        final cubit = context.read<TasksCubit>();
        cubit.delete(task);
        showMessage(
          context,
          l10n.taskDeleted,
          action: SnackBarAction(
            label: l10n.undo,
            onPressed: () => cubit.save(task),
          ),
        );
      },
      child: TaskCard(task: task, heroScope: 'tasks'),
    );
  }
}
