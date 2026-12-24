import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../bloc/profile/profile_cubit.dart';
import '../bloc/tasks/tasks_cubit.dart';
import '../bloc/tasks/tasks_state.dart';
import '../l10n/app_localizations.dart';
import '../utils/deadline.dart';
import '../widgets/appear.dart';
import '../widgets/state_view.dart';
import '../widgets/task_card.dart';
import '../widgets/week_load.dart';
import 'task_form_screen.dart';

/// Главная: нагрузка на неделю, прогресс и ближайшие дедлайны.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onOpenTasks});

  final VoidCallback onOpenTasks;

  static const _upcomingLimit = 4;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<TasksCubit, TasksState>(
          builder: (context, state) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
              children: [
                const _Greeting(),
                const SizedBox(height: 20),
                ...switch (state.status) {
                  TasksStatus.loading => [
                    const Padding(
                      padding: EdgeInsets.all(48),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ],
                  TasksStatus.failure => [
                    StateView.failure(
                      state.failure,
                      l10n: l10n,
                      onRetry: context.read<TasksCubit>().load,
                    ),
                  ],
                  TasksStatus.success => _buildContent(context, state, l10n),
                },
              ],
            );
          },
        ),
      ),
    );
  }

  List<Widget> _buildContent(
    BuildContext context,
    TasksState state,
    AppLocalizations l10n,
  ) {
    final today = DateTime.now();
    final active = state.activeTasks;
    final upcoming = active.take(_upcomingLimit).toList();

    return [
      WeekLoad(start: today, load: weekLoad(state.tasks, today)),
      const SizedBox(height: 12),
      if (state.tasks.isNotEmpty)
        _ProgressCard(done: state.doneCount, total: state.tasks.length),
      const SizedBox(height: 24),
      Row(
        children: [
          Expanded(
            child: Text(
              l10n.upcomingDeadlines,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          if (active.length > _upcomingLimit)
            TextButton(onPressed: onOpenTasks, child: Text(l10n.allTasks)),
        ],
      ),
      const SizedBox(height: 12),
      if (upcoming.isEmpty)
        Card(
          child: StateView(
            icon: Icons.event_available_rounded,
            title: l10n.noDeadlinesTitle,
            message: l10n.noDeadlinesText,
            actionLabel: l10n.addTask,
            onAction: () => TaskFormScreen.open(context),
          ),
        ),
      for (final (index, task) in upcoming.indexed)
        Padding(
          key: ValueKey(task.id),
          padding: const EdgeInsets.only(bottom: 10),
          child: Appear(
            order: index,
            child: TaskCard(task: task, heroScope: 'home'),
          ),
        ),
    ];
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final today = DateFormat.MMMMEEEEd(languageCode).format(DateTime.now());

    // Перерисовываемся только при смене имени, а не всего профиля.
    final name = context.select(
      (ProfileCubit cubit) => cubit.state.profile?.name ?? '',
    );
    final firstName = name.trim().split(' ').first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          today[0].toUpperCase() + today.substring(1),
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          firstName.isEmpty ? l10n.greetingNoName : l10n.greeting(firstName),
          style: theme.textTheme.headlineMedium,
        ),
      ],
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.progress,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    l10n.progressValue(done, total),
                    textAlign: TextAlign.end,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Полоска плавно доезжает до нового значения.
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: done / total),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) => LinearProgressIndicator(
                value: value,
                minHeight: 10,
                borderRadius: BorderRadius.circular(5),
                backgroundColor: theme.colorScheme.outlineVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
