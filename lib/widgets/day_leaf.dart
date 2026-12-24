import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../utils/app_theme.dart';

/// Листок отрывного календаря с датой дедлайна — фирменный элемент UniPlan.
/// Цвет полоски показывает срочность.
class DayLeaf extends StatelessWidget {
  const DayLeaf({
    super.key,
    required this.date,
    required this.color,
    this.size = 52,
  });

  final DateTime date;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final languageCode = Localizations.localeOf(context).languageCode;
    final month = DateFormat.MMM(languageCode).format(date).replaceAll('.', '');

    // FittedBox масштабирует листок целиком, поэтому он плавно растёт,
    // когда перелетает из списка на экран задачи (Hero).
    return SizedBox(
      width: size,
      height: size * 1.12,
      child: FittedBox(
        child: Container(
          width: 52,
          height: 58,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: colors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(12),
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color, width: 1.5),
          ),
          child: Column(
            children: [
              Container(
                height: 19,
                width: double.infinity,
                color: color,
                alignment: Alignment.center,
                child: Text(
                  month,
                  maxLines: 1,
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    fontSize: 11,
                    height: 1,
                    fontWeight: FontWeight.w600,
                    color: colors.surfaceContainerLowest,
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    '${date.day}',
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(
                      fontFamily: AppTheme.numberFont,
                      fontSize: 20,
                      height: 1,
                      fontWeight: FontWeight.w600,
                      color: colors.onSurface,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
