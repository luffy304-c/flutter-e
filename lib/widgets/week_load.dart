import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../utils/app_theme.dart';

/// Нагрузка на неделю: сколько листков лежит на каждом из семи дней.
/// Сразу видно, где дедлайны собрались в кучу.
class WeekLoad extends StatelessWidget {
  const WeekLoad({super.key, required this.start, required this.load});

  final DateTime start;

  /// Количество дедлайнов по дням, 7 чисел.
  final List<int> load;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final total = load.fold(0, (sum, count) => sum + count);

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.weekLoad,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      l10n.deadlinesCount(total),
                      textAlign: TextAlign.end,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                for (var i = 0; i < load.length; i++)
                  Expanded(
                    child: _DayColumn(
                      day: DateTime(start.year, start.month, start.day + i),
                      count: load[i],
                      isToday: i == 0,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DayColumn extends StatelessWidget {
  const _DayColumn({
    required this.day,
    required this.count,
    required this.isToday,
  });

  final DateTime day;
  final int count;
  final bool isToday;

  static const _maxSheets = 5;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final languageCode = Localizations.localeOf(context).languageCode;
    final sheets = count.clamp(0, _maxSheets);

    // Три дедлайна в день — уже тяжело, подсвечиваем тёплым цветом.
    final sheetColor = count >= 3
        ? context.urgencyColors.accent
        : colors.primary;

    return Semantics(
      label:
          '${DateFormat.MMMMEEEEd(languageCode).format(day)}: '
          '${l10n.deadlinesCount(count)}',
      excludeSemantics: true,
      child: Column(
        children: [
          SizedBox(
            height: 60,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (sheets == 0)
                  Container(
                    width: 24,
                    height: 2,
                    color: colors.outlineVariant,
                  ),
                for (var i = 0; i < sheets; i++)
                  // Листки ложатся в стопку снизу вверх.
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: Duration(milliseconds: 260 + (sheets - i) * 70),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, child) => Opacity(
                      opacity: value,
                      child: Transform.translate(
                        offset: Offset(0, -10 * (1 - value)),
                        child: child,
                      ),
                    ),
                    child: Container(
                      width: 26,
                      height: 9,
                      margin: const EdgeInsets.only(top: 3),
                      decoration: BoxDecoration(
                        color: sheetColor,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            DateFormat.E(languageCode).format(day).replaceAll('.', ''),
            style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 4),
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isToday ? colors.primary : null,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '${day.day}',
              textScaler: TextScaler.noScaling,
              style: TextStyle(
                fontFamily: AppTheme.numberFont,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isToday ? colors.onPrimary : colors.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
