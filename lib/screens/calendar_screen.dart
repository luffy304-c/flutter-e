import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../bloc/holidays/holidays_cubit.dart';
import '../bloc/holidays/holidays_state.dart';
import '../bloc/tasks/tasks_cubit.dart';
import '../l10n/app_localizations.dart';
import '../models/holiday.dart';
import '../models/study_task.dart';
import '../utils/app_theme.dart';
import '../utils/deadline.dart';
import '../utils/holiday_names.dart';
import '../widgets/day_leaf.dart';
import '../widgets/month_grid.dart';
import '../widgets/state_view.dart';
import '../widgets/task_card.dart';
import 'task_form_screen.dart';

/// Календарь: дедлайны из Firestore и праздники из открытого API.
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _selectedDay = DateTime.now();
  DateTime _month = DateTime.now();

  void _changeMonth(DateTime month) {
    setState(() => _month = month);
    context.read<HolidaysCubit>().showYear(month.year);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;

    final tasks = context.select((TasksCubit cubit) => cubit.state.tasks);
    final holidays = context.watch<HolidaysCubit>().state;

    List<StudyTask> tasksOn(DateTime day) => [
      for (final task in tasks)
        if (isSameDay(task.deadline, day)) task,
    ];

    final dayTasks = tasksOn(_selectedDay);
    final dayHoliday = holidays.holidayOn(_selectedDay);
    final dayTitle = DateFormat.MMMMEEEEd(languageCode).format(_selectedDay);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabCalendar)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          MonthGrid(
            month: _month,
            selectedDay: _selectedDay,
            onDaySelected: (day) => setState(() => _selectedDay = day),
            onMonthChanged: _changeMonth,
            deadlinesOn: (day) =>
                tasksOn(day).where((task) => !task.isDone).length,
            isHoliday: (day) => holidays.holidayOn(day) != null,
          ),
          const SizedBox(height: 24),
          Text(
            dayTitle[0].toUpperCase() + dayTitle.substring(1),
            style: theme.textTheme.titleLarge,
          ),
          if (dayHoliday != null) ...[
            const SizedBox(height: 4),
            Text(
              '${l10n.publicHoliday}: '
              '${holidayName(dayHoliday, languageCode)}',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: context.urgencyColors.overdue,
              ),
            ),
          ],
          const SizedBox(height: 12),
          if (dayTasks.isEmpty)
            Text(
              l10n.noTasksOnDay,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          for (final task in dayTasks)
            Padding(
              key: ValueKey(task.id),
              padding: const EdgeInsets.only(bottom: 10),
              child: TaskCard(task: task, heroScope: 'calendar'),
            ),
          if (calendarDaysBetween(DateTime.now(), _selectedDay) >= 0)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                icon: const Icon(Icons.add_rounded),
                label: Text(l10n.addTask),
                onPressed: () =>
                    TaskFormScreen.open(context, day: _selectedDay),
              ),
            ),
          const SizedBox(height: 24),
          Text(
            l10n.holidaysOf('${holidays.year}'),
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          _HolidaysSection(state: holidays),
        ],
      ),
    );
  }
}

/// Все состояния запроса к API: загрузка, данные, пустой ответ, ошибка.
class _HolidaysSection extends StatelessWidget {
  const _HolidaysSection({required this.state});

  final HolidaysState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return switch (state.status) {
      HolidaysStatus.loading => const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: CircularProgressIndicator()),
      ),
      HolidaysStatus.failure => Card(
        child: StateView.failure(
          state.failure,
          l10n: l10n,
          onRetry: context.read<HolidaysCubit>().retry,
        ),
      ),
      HolidaysStatus.empty => Card(
        child: StateView(
          icon: Icons.event_busy_rounded,
          title: l10n.holidaysEmpty,
          actionLabel: l10n.retry,
          onAction: context.read<HolidaysCubit>().retry,
        ),
      ),
      HolidaysStatus.success => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (state.isFromCache)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  const Icon(Icons.wifi_off_rounded, size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(l10n.holidaysCached)),
                ],
              ),
            ),
          Card(
            child: Column(
              children: [
                for (final (index, holiday) in state.holidays.indexed) ...[
                  if (index > 0) const Divider(),
                  _HolidayRow(holiday: holiday),
                ],
              ],
            ),
          ),
        ],
      ),
    };
  }
}

class _HolidayRow extends StatelessWidget {
  const _HolidayRow({required this.holiday});

  final Holiday holiday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final isPast = calendarDaysBetween(DateTime.now(), holiday.date) < 0;
    final colors = context.urgencyColors;

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          DayLeaf(
            date: holiday.date,
            color: isPast ? colors.later : colors.overdue,
            size: 44,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              holidayName(holiday, languageCode),
              style: theme.textTheme.bodyLarge?.copyWith(
                color: isPast ? theme.colorScheme.onSurfaceVariant : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
