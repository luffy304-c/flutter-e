import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../utils/app_theme.dart';
import '../utils/deadline.dart';

/// Сетка месяца. Точки под числом — дедлайны, цветное число — праздник.
class MonthGrid extends StatelessWidget {
  const MonthGrid({
    super.key,
    required this.month,
    required this.selectedDay,
    required this.onDaySelected,
    required this.onMonthChanged,
    required this.deadlinesOn,
    required this.isHoliday,
  });

  /// Любой день нужного месяца.
  final DateTime month;
  final DateTime selectedDay;
  final ValueChanged<DateTime> onDaySelected;
  final ValueChanged<DateTime> onMonthChanged;
  final int Function(DateTime day) deadlinesOn;
  final bool Function(DateTime day) isHoliday;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;

    final firstDay = DateTime(month.year, month.month);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    // Неделя начинается с понедельника: weekday у понедельника равен 1.
    final emptyCells = firstDay.weekday - 1;
    final weeks = ((emptyCells + daysInMonth) / 7).ceil();
    // 1 января 2024 года — понедельник, от него берём названия дней недели.
    final monday = DateTime(2024);

    final title = DateFormat('LLLL y', languageCode).format(firstDay);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            Row(
              children: [
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title[0].toUpperCase() + title.substring(1),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: l10n.previousMonth,
                  icon: const Icon(Icons.chevron_left_rounded),
                  onPressed: () =>
                      onMonthChanged(DateTime(month.year, month.month - 1)),
                ),
                IconButton(
                  tooltip: l10n.nextMonth,
                  icon: const Icon(Icons.chevron_right_rounded),
                  onPressed: () =>
                      onMonthChanged(DateTime(month.year, month.month + 1)),
                ),
              ],
            ),
            Row(
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: Text(
                      DateFormat.E(languageCode)
                          .format(monday.add(Duration(days: i)))
                          .replaceAll('.', ''),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            for (var week = 0; week < weeks; week++)
              Row(
                children: [
                  for (var column = 0; column < 7; column++)
                    Expanded(
                      child: _buildCell(
                        week * 7 + column - emptyCells + 1,
                        daysInMonth,
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCell(int number, int daysInMonth) {
    if (number < 1 || number > daysInMonth) return const SizedBox(height: 48);

    final day = DateTime(month.year, month.month, number);
    return _DayCell(
      day: day,
      isSelected: isSameDay(day, selectedDay),
      isToday: isSameDay(day, DateTime.now()),
      isHoliday: isHoliday(day),
      deadlines: deadlinesOn(day),
      onTap: () => onDaySelected(day),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.isSelected,
    required this.isToday,
    required this.isHoliday,
    required this.deadlines,
    required this.onTap,
  });

  final DateTime day;
  final bool isSelected;
  final bool isToday;
  final bool isHoliday;
  final int deadlines;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final languageCode = Localizations.localeOf(context).languageCode;
    final holidayColor = context.urgencyColors.overdue;

    final numberColor = isSelected
        ? colors.onPrimary
        : (isHoliday ? holidayColor : colors.onSurface);

    return Semantics(
      button: true,
      selected: isSelected,
      label: [
        DateFormat.MMMMEEEEd(languageCode).format(day),
        if (isHoliday) l10n.publicHoliday,
        if (deadlines > 0) l10n.deadlinesCount(deadlines),
      ].join(', '),
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          height: 48,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: isSelected ? colors.primary : null,
                borderRadius: BorderRadius.circular(12),
                border: isToday && !isSelected
                    ? Border.all(color: colors.primary, width: 1.5)
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${day.day}',
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(
                      fontFamily: AppTheme.numberFont,
                      fontSize: 13,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                      color: numberColor,
                    ),
                  ),
                  const SizedBox(height: 3),
                  SizedBox(
                    height: 5,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < deadlines.clamp(0, 3); i++)
                          Container(
                            width: 5,
                            height: 5,
                            margin: const EdgeInsets.symmetric(horizontal: 1),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected
                                  ? colors.onPrimary
                                  : colors.primary,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
